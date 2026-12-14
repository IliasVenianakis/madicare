import 'dart:async';
import 'dart:developer';
import 'dart:isolate';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../data/models/medicine.dart';
import '../data/repositories/medicine_repository.dart';
import '../data/repositories/session_store.dart';
import 'medicine_reminder_scheduler.dart';
import 'notification_ids.dart';

/// Notification channels, listeners and the handlers of the action buttons.
///
/// The handlers are static and marked as entry points because Android may
/// run them in a background isolate while the app is closed. There, nothing
/// from the UI exists (no blocs, no logged-in user in memory, maybe no
/// Firebase), so everything they need comes from the payload and the files.
class NotificationService {
  NotificationService._();

  static const String _portName = 'medicare_medicine_changes';
  static ReceivePort? _port;
  static final StreamController<int> _medicineChanges =
      StreamController<int>.broadcast();

  /// Ids of medicines changed by a notification action, so the UI reloads.
  static Stream<int> get medicineChanges => _medicineChanges.stream;

  /// Set by the app: called when a notification asks to open a tab
  /// (0 = home, 1 = doctors).
  static void Function(int tab)? openTab;

  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelGroupKey: 'doctor_channel_group',
          channelKey: NotificationIds.doctorChannel,
          channelName: 'Doctor Notification',
          channelDescription: 'Doctor notifications channel',
          importance: NotificationImportance.High,
          onlyAlertOnce: false,
        ),
        NotificationChannel(
          channelGroupKey: 'medicine_channel_group',
          channelKey: NotificationIds.medicineChannel,
          channelName: 'Medicine Notification',
          channelDescription: 'Medicine notifications channel',
          importance: NotificationImportance.Max,
          onlyAlertOnce: false,
        ),
      ],
      channelGroups: [
        NotificationChannelGroup(
            channelGroupKey: 'doctor_channel_group',
            channelGroupName: 'Doctor Group'),
        NotificationChannelGroup(
            channelGroupKey: 'medicine_channel_group',
            channelGroupName: 'Medicine Group'),
      ],
    );
  }

  /// Call once from the UI isolate after [initialize].
  static Future<void> startListening() async {
    _port?.close();
    IsolateNameServer.removePortNameMapping(_portName);
    _port = ReceivePort()
      ..listen((message) {
        if (message is int) _medicineChanges.add(message);
      });
    IsolateNameServer.registerPortWithName(_port!.sendPort, _portName);

    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceived,
      onNotificationCreatedMethod: onNotificationCreated,
      onNotificationDisplayedMethod: onNotificationDisplayed,
      onDismissActionReceivedMethod: onDismissActionReceived,
    );
  }

  static Future<bool> requestPermissionIfNeeded() async {
    final allowed = await AwesomeNotifications().isNotificationAllowed();
    if (allowed) return true;
    return AwesomeNotifications().requestPermissionToSendNotifications(
      permissions: const [
        NotificationPermission.Alert,
        NotificationPermission.Sound,
        NotificationPermission.Badge,
        NotificationPermission.Vibration,
        NotificationPermission.Light,
        NotificationPermission.PreciseAlarms,
      ],
    );
  }

  // ----------------------------------------------------------- handlers --

  @pragma('vm:entry-point')
  static Future<void> onNotificationCreated(ReceivedNotification n) async {}

  @pragma('vm:entry-point')
  static Future<void> onNotificationDisplayed(ReceivedNotification n) async {}

  @pragma('vm:entry-point')
  static Future<void> onDismissActionReceived(ReceivedAction a) async {}

  @pragma('vm:entry-point')
  static Future<void> onActionReceived(ReceivedAction action) async {
    try {
      if (action.channelKey == NotificationIds.medicineChannel) {
        if (action.buttonKeyPressed == 'take') {
          await _handleTake(action);
        } else if (action.buttonKeyPressed.isEmpty) {
          openTab?.call(0); // tapped the notification itself
        }
      } else if (action.channelKey == NotificationIds.doctorChannel) {
        if (action.buttonKeyPressed == 'info' || action.buttonKeyPressed.isEmpty) {
          openTab?.call(1);
        }
      }
    } catch (e, s) {
      log('Notification action failed', error: e, stackTrace: s);
    }
  }

  static Future<void> _handleTake(ReceivedAction action) async {
    final parsed = DosePayload.parse(action.payload);
    if (parsed == null) return;
    final (medicineId, doseIndex) = parsed;

    final user =
        action.payload?[DosePayload.user] ?? await SessionStore().currentUser();
    if (user == null || user.isEmpty) return;

    final updated = await MedicineRepository().takeDose(
      user,
      medicineId,
      doseIndex,
      // Only upload if Firebase is ready in this isolate; otherwise the
      // change stays marked as dirty and the next sync uploads it.
      push: Firebase.apps.isNotEmpty,
    );
    if (updated == null) return;

    await showRefillReminderIfNeeded(updated);
    await MedicineReminderScheduler().topUp(updated);

    // Tell the UI isolate (if the app is open) to reload.
    IsolateNameServer.lookupPortByName(_portName)?.send(medicineId);
  }

  /// Shows the "refill" notification when the quantity reached the
  /// threshold the user chose.
  static Future<void> showRefillReminderIfNeeded(Medicine m) async {
    if (!m.hasRefillReminder) return;
    if (m.sumOfMedicine > m.sumOfMedicineThatNeedsReminder) return;
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: NotificationIds.refill(m.id),
        channelKey: NotificationIds.medicineChannel,
        title: 'Refill medicine',
        body: 'You only have ${m.sumOfMedicine} ${doseUnit(m.medicineType)} '
            'of ${m.medicineName} left',
        color: Colors.orange,
        autoDismissible: true,
      ),
    );
  }

  /// Removes the shown reminder(s) of a medicine, e.g. after "take" or
  /// "skip" in the app.
  static Future<void> dismissShown(int medicineId) =>
      AwesomeNotifications()
          .dismissNotificationsByGroupKey(NotificationIds.medicineGroup(medicineId));
}

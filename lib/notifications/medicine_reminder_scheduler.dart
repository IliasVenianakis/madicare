import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

import '../core/dates.dart';
import '../core/formatters.dart';
import '../data/models/medicine.dart';
import 'notification_ids.dart';
import 'recurrence.dart';

/// Schedules the dose reminders of a medicine.
///
/// * Every day / specific weekdays: one repeating cron alarm per dose time.
///   A calendar cron describes these rules exactly, so they work forever,
///   also when the app is never opened.
/// * Every N days / weeks / months: a cron cannot count days from a start
///   date (`/2` in the day-of-month field means "odd days of the month"
///   and restarts every month). So the exact next dates are computed here
///   and one alarm is set for each. The window is topped up whenever the
///   app opens, a sync runs, or the user presses "take" on a reminder.
///
/// Cron format: seconds minutes hours day-of-month month day-of-week year.
/// The seconds field must be `0`; `*` would fire every second of that minute.
class MedicineReminderScheduler {
  MedicineReminderScheduler({AwesomeNotifications? notifications})
      : _notifications = notifications ?? AwesomeNotifications();

  final AwesomeNotifications _notifications;

  /// Max alarms one medicine may hold (Android limits alarms per app).
  static const int maxAlarmsPerMedicine = 40;

  /// How far ahead one-off alarms are created.
  static const int windowDays = 90;

  /// Replaces every scheduled reminder of [medicine].
  Future<void> schedule(Medicine medicine) async {
    await cancel(medicine.id, dismissShown: false);

    final rule = Recurrence.of(medicine);
    final doses = medicine.doseCount;
    if (rule.kind == RecurrenceKind.none || doses == 0) return;

    final now = DateTime.now();
    if (!isNoEndDate(medicine.endingDate) &&
        dayOf(medicine.endingDate).isBefore(dayOf(now))) {
      return; // treatment finished
    }

    if (rule.isCalendarAligned) {
      await _scheduleCron(medicine, rule, doses);
    } else {
      await _scheduleOneOff(medicine, rule, doses, now);
    }
  }

  /// Re-creates the one-off window. Cron based reminders need nothing.
  Future<void> topUp(Medicine medicine) async {
    if (!Recurrence.of(medicine).isCalendarAligned) await schedule(medicine);
  }

  Future<void> scheduleAll(Iterable<Medicine> medicines) async {
    for (final m in medicines) {
      try {
        await schedule(m);
      } catch (e) {
        log('Could not schedule ${m.medicineName}: $e');
      }
    }
  }

  /// Removes the reminders of one medicine. With [dismissShown] the
  /// notifications already on screen go away too.
  Future<void> cancel(int medicineId, {bool dismissShown = true}) async {
    final group = NotificationIds.medicineGroup(medicineId);
    if (dismissShown) {
      await _notifications.cancelNotificationsByGroupKey(group);
    } else {
      await _notifications.cancelSchedulesByGroupKey(group);
    }
  }

  Future<void> cancelAll() =>
      _notifications.cancelNotificationsByChannelKey(NotificationIds.medicineChannel);

  /// Removes every scheduled medicine alarm but keeps what is on screen.
  /// Used before re-creating all reminders, so no alarm of a deleted
  /// medicine can survive.
  Future<void> cancelAllSchedules() =>
      _notifications.cancelSchedulesByChannelKey(NotificationIds.medicineChannel);

  // ----------------------------------------------------------------------

  Future<void> _scheduleCron(Medicine m, Recurrence rule, int doses) async {
    final timeZone = await _notifications.getLocalTimeZoneIdentifier();
    final now = DateTime.now();
    final startOfTreatment = DateTime(
        m.startingDate.year, m.startingDate.month, m.startingDate.day);
    final initial = startOfTreatment.isAfter(now) ? startOfTreatment : now;
    final expiration = isNoEndDate(m.endingDate)
        ? null
        : DateTime(m.endingDate.year, m.endingDate.month, m.endingDate.day,
            23, 59, 59);

    final dayField = rule.kind == RecurrenceKind.weekdays
        ? '? * ${(rule.weekdays.toList()..sort()).map(_cronDay).join(',')}'
        : '* * ?';

    for (var i = 0; i < doses; i++) {
      final t = m.dateTimeList[i];
      // seconds minutes hours day-of-month month day-of-week year
      final cron = '0 ${t.minute} ${t.hour} $dayField *';
      await _create(
        m,
        doseIndex: i,
        id: NotificationIds.medicineSlot(m.id, i),
        schedule: NotificationAndroidCrontab(
          timeZone: timeZone,
          crontabExpression: cron,
          initialDateTime: initial.toUtc(),
          expirationDateTime: expiration?.toUtc(),
          allowWhileIdle: true,
          preciseAlarm: true,
        ),
      );
    }
  }

  Future<void> _scheduleOneOff(
      Medicine m, Recurrence rule, int doses, DateTime now) async {
    final days = rule.nextDays(
      from: now,
      start: m.startingDate,
      end: m.endingDate,
      limit: maxAlarmsPerMedicine,
      horizonDays: rule.kind == RecurrenceKind.everyNMonths
          ? 31 * (rule.interval * 3 + 1)
          : windowDays,
    );

    var slot = 0;
    for (final day in days) {
      for (var i = 0; i < doses; i++) {
        if (slot >= maxAlarmsPerMedicine) return;
        final t = m.dateTimeList[i];
        final at = DateTime(day.year, day.month, day.day, t.hour, t.minute);
        if (!at.isAfter(now)) continue;
        await _create(
          m,
          doseIndex: i,
          id: NotificationIds.medicineSlot(m.id, slot++),
          schedule: NotificationCalendar.fromDate(
            date: at,
            allowWhileIdle: true,
            preciseAlarm: true,
          ),
        );
      }
    }
  }

  Future<void> _create(
    Medicine m, {
    required int doseIndex,
    required int id,
    required NotificationSchedule schedule,
  }) {
    final dose = m.pillList[doseIndex];
    return _notifications.createNotification(
      content: NotificationContent(
        id: id,
        channelKey: NotificationIds.medicineChannel,
        groupKey: NotificationIds.medicineGroup(m.id),
        title: 'Hi, it\'s time for your medication',
        body: 'Take $dose ${doseUnit(m.medicineType)} of ${m.medicineName}'
            '${m.specificInstructionsForMedication.isEmpty ? '' : ' (${m.specificInstructionsForMedication.toLowerCase()})'}.',
        color: Colors.lightBlue,
        category: NotificationCategory.Reminder,
        wakeUpScreen: true,
        autoDismissible: true,
        payload: DosePayload.build(m.owner, m.id, doseIndex),
      ),
      schedule: schedule,
      actionButtons: [
        NotificationActionButton(
          key: 'take',
          label: 'Take',
          color: Colors.blue,
          actionType: ActionType.SilentBackgroundAction,
        ),
        NotificationActionButton(
          key: 'skip',
          label: 'Skip',
          color: Colors.red,
          isDangerousOption: true,
          actionType: ActionType.DismissAction,
        ),
      ],
    );
  }

  static String _cronDay(int weekday) =>
      const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][weekday - 1];
}

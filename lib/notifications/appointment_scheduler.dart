import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

import '../data/models/doctor.dart';
import 'notification_ids.dart';

/// Reminder for an appointment with a doctor, at the exact date and time.
class AppointmentScheduler {
  AppointmentScheduler({AwesomeNotifications? notifications})
      : _notifications = notifications ?? AwesomeNotifications();

  final AwesomeNotifications _notifications;

  Future<void> schedule(Doctor doctor) async {
    await cancel(doctor.id);
    if (!doctor.hasAppointment) return;
    final at = doctor.appointmentDate.toLocal();
    if (!at.isAfter(DateTime.now())) return;

    await _notifications.createNotification(
      content: NotificationContent(
        id: NotificationIds.appointment(doctor.id),
        channelKey: NotificationIds.doctorChannel,
        title: 'Doctor\'s appointment',
        body: 'You have an appointment with dr. ${doctor.surname} ${doctor.name}',
        color: Colors.lightBlue,
        category: NotificationCategory.Reminder,
        autoDismissible: true,
        payload: {'kind': 'appointment', 'doctorId': '${doctor.id}'},
      ),
      schedule: NotificationCalendar.fromDate(
        date: at,
        allowWhileIdle: true,
        preciseAlarm: true,
      ),
      actionButtons: [
        NotificationActionButton(key: 'info', label: 'Info', color: Colors.blue),
        NotificationActionButton(
          key: 'exit',
          label: 'Exit',
          color: Colors.red,
          actionType: ActionType.DismissAction,
        ),
      ],
    );
  }

  Future<void> scheduleAll(Iterable<Doctor> doctors) async {
    for (final d in doctors) {
      await schedule(d);
    }
  }

  Future<void> cancel(int doctorId) async {
    await _notifications.cancel(NotificationIds.appointment(doctorId));
    // Ids below 1000 can never belong to a medicine reminder.
    if (doctorId < 1000) {
      await _notifications.cancel(NotificationIds.legacyAppointment(doctorId));
    }
  }

  Future<void> cancelAll() =>
      _notifications.cancelNotificationsByChannelKey(NotificationIds.doctorChannel);

  Future<void> cancelAllSchedules() =>
      _notifications.cancelSchedulesByChannelKey(NotificationIds.doctorChannel);
}

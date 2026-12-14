import 'dart:async';
import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/connectivity.dart';
import '../../data/models/doctor.dart';
import '../../data/models/medicine.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/connection_repository.dart';
import '../../data/repositories/doctor_repository.dart';
import '../../data/repositories/medicine_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../notifications/appointment_scheduler.dart';
import '../../notifications/medicine_reminder_scheduler.dart';

class SyncState extends Equatable {
  const SyncState({
    this.syncing = false,
    this.lastSync,
    this.revision = 0,
    this.profile,
    this.message,
    this.messageId = 0,
  });

  final bool syncing;
  final DateTime? lastSync;

  /// Incremented after every sync that finished, so listeners reload.
  final int revision;

  /// Profile as it came back from the sync.
  final UserProfile? profile;
  final String? message;
  final int messageId;

  @override
  List<Object?> get props => [syncing, lastSync, revision, profile, message, messageId];
}

/// Keeps local data and Firestore in step while a user is signed in:
/// once at start, every 15 minutes, when the app comes back to the
/// foreground and when the user presses "Restore from cloud".
/// Only one timer runs, and it stops on logout.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit({
    required MedicineRepository medicines,
    required DoctorRepository doctors,
    required UserRepository users,
    required ConnectionRepository connections,
    required MedicineReminderScheduler reminders,
    required AppointmentScheduler appointments,
    this.interval = const Duration(minutes: 15),
  })  : _medicines = medicines,
        _doctors = doctors,
        _users = users,
        _connections = connections,
        _reminders = reminders,
        _appointments = appointments,
        super(const SyncState());

  final MedicineRepository _medicines;
  final DoctorRepository _doctors;
  final UserRepository _users;
  final ConnectionRepository _connections;
  final MedicineReminderScheduler _reminders;
  final AppointmentScheduler _appointments;
  final Duration interval;

  Timer? _timer;
  String? _user;
  DateTime? _lastTopUp;
  Future<void>? _running;

  /// Starts syncing for [user] and (re)creates all reminders once.
  Future<void> start(String user) async {
    stop();
    _user = user;
    // Rebuild all reminders from local data (works offline). Clearing the
    // channels first removes alarms that no longer belong to any medicine.
    try {
      await _reminders.cancelAllSchedules();
      await _appointments.cancelAllSchedules();
      await _reminders.scheduleAll(await _medicines.list(user));
      await _appointments.scheduleAll(await _doctors.list(user));
    } catch (e) {
      log('Could not rebuild reminders: $e');
    }
    _lastTopUp = DateTime.now();
    _timer = Timer.periodic(interval, (_) => syncNow());
    await syncNow();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _user = null;
  }

  /// Runs a sync now; calls made while one is running wait for it.
  Future<void> syncNow({bool userRequested = false}) {
    return _running ??= _sync(userRequested).whenComplete(() => _running = null);
  }

  Future<void> _sync(bool userRequested) async {
    final user = _user;
    if (user == null) return;
    if (!await isOnline()) {
      if (userRequested) _message('You don’t have a connection');
      return;
    }
    emit(_copy(syncing: true));
    try {
      final before = await _medicines.list(user);
      final medicines = await _medicines.sync(user);
      await _rescheduleChanged(before, medicines);

      final doctorsBefore = await _doctors.list(user);
      final doctors = await _doctors.sync(user);
      await _rescheduleAppointments(doctorsBefore, doctors);
      await _connections.publish(user, doctors);

      final profile = await _users.sync(user);
      if (_user != user || isClosed) return; // logged out meanwhile
      emit(SyncState(
        lastSync: DateTime.now(),
        revision: state.revision + 1,
        profile: profile,
        message: userRequested ? 'Your data is up to date' : null,
        messageId: userRequested ? state.messageId + 1 : state.messageId,
      ));
    } catch (e, s) {
      log('Sync failed', error: e, stackTrace: s);
      if (!isClosed) {
        emit(_copy(syncing: false));
        if (userRequested) _message('Sync failed, try again later');
      }
    }
  }

  Future<void> _rescheduleChanged(List<Medicine> before, List<Medicine> after) async {
    final old = {for (final m in before) m.id: m};
    final now = {for (final m in after) m.id: m};
    for (final id in old.keys.where((id) => !now.containsKey(id))) {
      await _reminders.cancel(id);
    }
    for (final m in after) {
      final previous = old[m.id];
      // Compare content, not the dirty flag that the sync just cleared.
      if (previous == null || previous.synced() != m.synced()) {
        await _reminders.schedule(m);
      } else if (topUpDue) {
        await _reminders.topUp(m); // keep the one-off window filled
      }
    }
    _lastTopUp = DateTime.now();
  }

  /// One-off reminders are refilled at most once a day by the sync.
  bool get topUpDue {
    final last = _lastTopUp;
    final now = DateTime.now();
    return last == null ||
        last.year != now.year ||
        last.month != now.month ||
        last.day != now.day;
  }

  Future<void> _rescheduleAppointments(List<Doctor> before, List<Doctor> after) async {
    final old = {for (final d in before) d.id: d};
    final ids = after.map((d) => d.id).toSet();
    for (final id in old.keys.where((id) => !ids.contains(id))) {
      await _appointments.cancel(id);
    }
    for (final d in after) {
      if (old[d.id]?.appointmentDate != d.appointmentDate) {
        await _appointments.schedule(d);
      }
    }
  }

  void _message(String text) => emit(SyncState(
        syncing: false,
        lastSync: state.lastSync,
        revision: state.revision,
        profile: state.profile,
        message: text,
        messageId: state.messageId + 1,
      ));

  SyncState _copy({required bool syncing}) => SyncState(
        syncing: syncing,
        lastSync: state.lastSync,
        revision: state.revision,
        profile: state.profile,
        message: null,
        messageId: state.messageId,
      );

  @override
  Future<void> close() {
    stop();
    return super.close();
  }
}

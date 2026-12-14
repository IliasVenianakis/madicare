import 'dart:async';
import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/id_generator.dart';
import '../../data/models/medicine.dart';
import '../../data/repositories/medicine_repository.dart';
import '../../notifications/medicine_reminder_scheduler.dart';
import '../../notifications/notification_service.dart';

// ------------------------------------------------------------------ events --

sealed class MedicinesEvent {
  const MedicinesEvent();
}

/// Load the medicines of [user] (after login / app start).
final class MedicinesStarted extends MedicinesEvent {
  const MedicinesStarted(this.user);
  final String user;
}

/// Reload from the local file (after a sync, or a notification action).
final class MedicinesRefreshed extends MedicinesEvent {
  const MedicinesRefreshed();
}

final class MedicineSaved extends MedicinesEvent {
  const MedicineSaved(this.medicine);
  final Medicine medicine;
}

final class MedicineDeleted extends MedicinesEvent {
  const MedicineDeleted(this.id);
  final int id;
}

final class DoseTaken extends MedicinesEvent {
  const DoseTaken(this.id, this.doseIndex);
  final int id;
  final int doseIndex;
}

final class DoseSkipped extends MedicinesEvent {
  const DoseSkipped(this.id);
  final int id;
}

final class MedicinesCleared extends MedicinesEvent {
  const MedicinesCleared();
}

// ------------------------------------------------------------------- state --

enum MedicinesStatus { initial, loading, ready, failure }

class MedicinesState extends Equatable {
  const MedicinesState({
    this.status = MedicinesStatus.initial,
    this.user = '',
    this.items = const [],
    this.error,
  });

  final MedicinesStatus status;
  final String user;
  final List<Medicine> items;
  final String? error;

  Medicine? byId(int id) {
    for (final m in items) {
      if (m.id == id) return m;
    }
    return null;
  }

  MedicinesState copyWith({
    MedicinesStatus? status,
    String? user,
    List<Medicine>? items,
    String? error,
  }) =>
      MedicinesState(
        status: status ?? this.status,
        user: user ?? this.user,
        items: items ?? this.items,
        error: error,
      );

  @override
  List<Object?> get props => [status, user, items, error];
}

// -------------------------------------------------------------------- bloc --

/// The user's medicines. Every change goes through here: it is saved
/// (local first, then Firestore) and the reminders are re-created, so the
/// data and the alarms always match.
class MedicinesBloc extends Bloc<MedicinesEvent, MedicinesState> {
  MedicinesBloc({
    required MedicineRepository repository,
    required MedicineReminderScheduler reminders,
    IdGenerator? ids,
  })  : _repository = repository,
        _reminders = reminders,
        _ids = ids ?? IdGenerator(),
        super(const MedicinesState()) {
    on<MedicinesStarted>(_onStarted);
    on<MedicinesRefreshed>(_onRefreshed);
    on<MedicineSaved>(_onSaved);
    on<MedicineDeleted>(_onDeleted);
    on<DoseTaken>(_onDoseTaken);
    on<DoseSkipped>(_onDoseSkipped);
    on<MedicinesCleared>((_, emit) => emit(const MedicinesState()));

    // "Take" pressed on a notification while the app is open.
    _notificationSub = NotificationService.medicineChanges
        .listen((_) => add(const MedicinesRefreshed()));
  }

  final MedicineRepository _repository;
  final MedicineReminderScheduler _reminders;
  final IdGenerator _ids;
  late final StreamSubscription<int> _notificationSub;

  /// A free id for a new medicine.
  Future<int> newId() async => _ids.next(await _repository.allIds());

  Future<void> _onStarted(MedicinesStarted e, Emitter<MedicinesState> emit) async {
    emit(MedicinesState(status: MedicinesStatus.loading, user: e.user));
    await _load(emit, e.user);
  }

  Future<void> _onRefreshed(
      MedicinesRefreshed e, Emitter<MedicinesState> emit) async {
    if (state.user.isEmpty) return;
    await _load(emit, state.user);
  }

  Future<void> _onSaved(MedicineSaved e, Emitter<MedicinesState> emit) async {
    var medicine = e.medicine.copyWith(owner: state.user);
    if (medicine.id == 0) medicine = medicine.copyWith(id: await newId());
    try {
      final saved = await _repository.save(medicine);
      await _reminders.schedule(saved);
    } catch (err) {
      log('Saving medicine failed: $err');
      emit(state.copyWith(error: 'Could not save ${medicine.medicineName}'));
    }
    await _load(emit, state.user);
  }

  Future<void> _onDeleted(MedicineDeleted e, Emitter<MedicinesState> emit) async {
    await _reminders.cancel(e.id);
    await _repository.delete(state.user, e.id);
    await _load(emit, state.user);
  }

  Future<void> _onDoseTaken(DoseTaken e, Emitter<MedicinesState> emit) async {
    await NotificationService.dismissShown(e.id);
    final updated = await _repository.takeDose(state.user, e.id, e.doseIndex);
    if (updated != null) {
      await NotificationService.showRefillReminderIfNeeded(updated);
      await _reminders.topUp(updated);
    }
    await _load(emit, state.user);
  }

  Future<void> _onDoseSkipped(DoseSkipped e, Emitter<MedicinesState> emit) =>
      NotificationService.dismissShown(e.id);

  Future<void> _load(Emitter<MedicinesState> emit, String user) async {
    try {
      final items = await _repository.list(user);
      emit(MedicinesState(
          status: MedicinesStatus.ready, user: user, items: items));
    } catch (err) {
      log('Reading medicines failed: $err');
      emit(state.copyWith(
          status: MedicinesStatus.failure,
          error: 'Could not read the saved medicines'));
    }
  }

  @override
  Future<void> close() {
    _notificationSub.cancel();
    return super.close();
  }
}

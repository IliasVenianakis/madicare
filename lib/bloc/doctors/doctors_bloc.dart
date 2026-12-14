import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/id_generator.dart';
import '../../data/models/doctor.dart';
import '../../data/repositories/connection_repository.dart';
import '../../data/repositories/doctor_repository.dart';
import '../../notifications/appointment_scheduler.dart';

sealed class DoctorsEvent {
  const DoctorsEvent();
}

final class DoctorsStarted extends DoctorsEvent {
  const DoctorsStarted(this.user);
  final String user;
}

final class DoctorsRefreshed extends DoctorsEvent {
  const DoctorsRefreshed();
}

final class DoctorSaved extends DoctorsEvent {
  const DoctorSaved(this.doctor);
  final Doctor doctor;
}

final class DoctorDeleted extends DoctorsEvent {
  const DoctorDeleted(this.id);
  final int id;
}

final class DoctorsCleared extends DoctorsEvent {
  const DoctorsCleared();
}

enum DoctorsStatus { initial, loading, ready, failure }

class DoctorsState extends Equatable {
  const DoctorsState({
    this.status = DoctorsStatus.initial,
    this.user = '',
    this.items = const [],
    this.error,
  });

  final DoctorsStatus status;
  final String user;
  final List<Doctor> items;
  final String? error;

  @override
  List<Object?> get props => [status, user, items, error];
}

/// The user's doctors. Saving a doctor also updates the appointment
/// reminder and the doctor-patient connection used by the clinician site.
class DoctorsBloc extends Bloc<DoctorsEvent, DoctorsState> {
  DoctorsBloc({
    required DoctorRepository repository,
    required ConnectionRepository connections,
    required AppointmentScheduler appointments,
    IdGenerator? ids,
  })  : _repository = repository,
        _connections = connections,
        _appointments = appointments,
        _ids = ids ?? IdGenerator(),
        super(const DoctorsState()) {
    on<DoctorsStarted>(_onStarted);
    on<DoctorsRefreshed>(_onRefreshed);
    on<DoctorSaved>(_onSaved);
    on<DoctorDeleted>(_onDeleted);
    on<DoctorsCleared>((_, emit) => emit(const DoctorsState()));
  }

  final DoctorRepository _repository;
  final ConnectionRepository _connections;
  final AppointmentScheduler _appointments;
  final IdGenerator _ids;

  Future<int> newId() async => _ids.next(await _repository.allIds());

  Future<void> _onStarted(DoctorsStarted e, Emitter<DoctorsState> emit) async {
    emit(DoctorsState(status: DoctorsStatus.loading, user: e.user));
    await _load(emit, e.user);
  }

  Future<void> _onRefreshed(DoctorsRefreshed e, Emitter<DoctorsState> emit) async {
    if (state.user.isEmpty) return;
    await _load(emit, state.user);
  }

  Future<void> _onSaved(DoctorSaved e, Emitter<DoctorsState> emit) async {
    try {
      final saved = await _repository.save(e.doctor.copyWith(owner: state.user));
      await _appointments.schedule(saved);
    } catch (err) {
      log('Saving doctor failed: $err');
    }
    await _load(emit, state.user);
    await _connections.publish(state.user, state.items);
  }

  Future<void> _onDeleted(DoctorDeleted e, Emitter<DoctorsState> emit) async {
    await _appointments.cancel(e.id);
    await _repository.delete(state.user, e.id);
    await _load(emit, state.user);
    await _connections.publish(state.user, state.items);
  }

  Future<void> _load(Emitter<DoctorsState> emit, String user) async {
    try {
      emit(DoctorsState(
          status: DoctorsStatus.ready,
          user: user,
          items: await _repository.list(user)));
    } catch (err) {
      log('Reading doctors failed: $err');
      emit(DoctorsState(
          status: DoctorsStatus.failure,
          user: user,
          items: state.items,
          error: 'Could not read the saved doctors'));
    }
  }
}

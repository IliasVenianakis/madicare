import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/connectivity.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/connection_repository.dart';
import '../../data/repositories/doctor_repository.dart';
import '../../data/repositories/medicine_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../notifications/appointment_scheduler.dart';
import '../../notifications/medicine_reminder_scheduler.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Who is signed in and their profile: login (online/offline), register,
/// password reset, logout, profile edits and account deletion.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository auth,
    required UserRepository users,
    required MedicineRepository medicines,
    required DoctorRepository doctors,
    required ConnectionRepository connections,
    required MedicineReminderScheduler reminders,
    required AppointmentScheduler appointments,
  })  : _auth = auth,
        _users = users,
        _medicines = medicines,
        _doctors = doctors,
        _connections = connections,
        _reminders = reminders,
        _appointments = appointments,
        super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<PasswordResetRequested>(_onPasswordReset);
    on<LogoutRequested>(_onLogout);
    on<ProfileUpdated>(_onProfileUpdated);
    on<ProfileSynced>((e, emit) => emit(state.copyWith(user: e.profile)));
    on<AccountDeletionRequested>(_onDeleteAccount);
  }

  final AuthRepository _auth;
  final UserRepository _users;
  final MedicineRepository _medicines;
  final DoctorRepository _doctors;
  final ConnectionRepository _connections;
  final MedicineReminderScheduler _reminders;
  final AppointmentScheduler _appointments;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final user = await _auth.restoreSession();
    emit(user == null
        ? state.copyWith(status: AuthStatus.unauthenticated, clearUser: true)
        : state.copyWith(status: AuthStatus.authenticated, user: user));
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(busy: true));
    try {
      final user = await _auth.signIn(event.email, event.password);
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        busy: false,
        message: 'Login Successfully',
        newMessage: true,
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(busy: false, message: e.message, newMessage: true));
    } catch (e) {
      log('Login failed: $e');
      emit(state.copyWith(
          busy: false, message: 'Login failed, try again', newMessage: true));
    }
  }

  Future<void> _onRegister(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(busy: true));
    try {
      await _auth.register(
        email: event.email,
        password: event.password,
        confirmPassword: event.confirmPassword,
        userName: event.userName,
      );
      emit(state.copyWith(
        busy: false,
        message: 'Registered Successfully',
        newMessage: true,
        registeredId: state.registeredId + 1,
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(busy: false, message: e.message, newMessage: true));
    } catch (e) {
      emit(state.copyWith(
          busy: false, message: 'An unexpected error occurred', newMessage: true));
    }
  }

  Future<void> _onPasswordReset(
      PasswordResetRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(busy: true));
    try {
      await _auth.sendPasswordReset(event.email);
      emit(state.copyWith(
        busy: false,
        message: 'Password Reset Email has been sent !',
        newMessage: true,
        resetSentId: state.resetSentId + 1,
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(busy: false, message: e.message, newMessage: true));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    await _reminders.cancelAll();
    await _appointments.cancelAll();
    await _auth.signOut();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onProfileUpdated(
      ProfileUpdated event, Emitter<AuthState> emit) async {
    final saved = await _users.save(event.profile);
    emit(state.copyWith(user: saved, message: 'Profile saved', newMessage: true));
  }

  Future<void> _onDeleteAccount(
      AccountDeletionRequested event, Emitter<AuthState> emit) async {
    final email = state.email;
    if (email.isEmpty) return;
    if (!await isOnline()) {
      emit(state.copyWith(
          message: 'You don’t have a connection', newMessage: true));
      return;
    }
    emit(state.copyWith(busy: true));
    try {
      // Fails early (wrong password) before anything is deleted.
      await _auth.reauthenticate(email, event.password);
      await _reminders.cancelAll();
      await _appointments.cancelAll();
      await _medicines.deleteAllFor(email);
      await _doctors.deleteAllFor(email);
      await _connections.deleteFor(email);
      await _users.deleteAllFor(email);
      await _auth.deleteAuthUser(email);
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } on AuthFailure catch (e) {
      emit(state.copyWith(busy: false, message: e.message, newMessage: true));
    } catch (e) {
      log('Account deletion failed: $e');
      emit(state.copyWith(
          busy: false, message: 'Could not delete the account', newMessage: true));
    }
  }
}

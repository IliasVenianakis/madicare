part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

/// App start: reopen the last session if there is one.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class LoginRequested extends AuthEvent {
  const LoginRequested(this.email, this.password);
  final String email;
  final String password;
}

final class RegisterRequested extends AuthEvent {
  const RegisterRequested({
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.userName,
  });
  final String email;
  final String password;
  final String confirmPassword;
  final String userName;
}

final class PasswordResetRequested extends AuthEvent {
  const PasswordResetRequested(this.email);
  final String email;
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

final class ProfileUpdated extends AuthEvent {
  const ProfileUpdated(this.profile);
  final UserProfile profile;
}

/// The profile was refreshed by the sync (no upload needed).
final class ProfileSynced extends AuthEvent {
  const ProfileSynced(this.profile);
  final UserProfile profile;
}

/// Needs the password: Firebase only deletes accounts that signed in
/// recently, so the user is re-authenticated first.
final class AccountDeletionRequested extends AuthEvent {
  const AccountDeletionRequested(this.password);
  final String password;
}

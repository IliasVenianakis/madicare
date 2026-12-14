part of 'auth_bloc.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.busy = false,
    this.message,
    this.messageId = 0,
    this.registeredId = 0,
    this.resetSentId = 0,
  });

  final AuthStatus status;

  /// Profile of the signed-in user.
  final UserProfile? user;

  /// A request is running (show a spinner / disable buttons).
  final bool busy;

  /// Message to show once in a snackbar. [messageId] changes every time so
  /// the same text can be shown twice.
  final String? message;
  final int messageId;

  /// Incremented after a successful registration / password reset e-mail,
  /// so the screens can react (navigate back) exactly once.
  final int registeredId;
  final int resetSentId;

  String get email => user?.email ?? '';
  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    bool clearUser = false,
    bool? busy,
    String? message,
    bool newMessage = false,
    int? registeredId,
    int? resetSentId,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      busy: busy ?? this.busy,
      message: newMessage ? message : this.message,
      messageId: newMessage ? messageId + 1 : messageId,
      registeredId: registeredId ?? this.registeredId,
      resetSentId: resetSentId ?? this.resetSentId,
    );
  }

  @override
  List<Object?> get props =>
      [status, user, busy, message, messageId, registeredId, resetSentId];
}

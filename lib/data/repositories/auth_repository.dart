import 'package:firebase_auth/firebase_auth.dart';

import '../../core/connectivity.dart';
import '../../core/password_hash.dart';
import '../models/user_profile.dart';
import 'session_store.dart';
import 'user_repository.dart';

/// Error with a message ready to be shown to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Sign-in, registration and account deletion, online and offline.
class AuthRepository {
  AuthRepository({
    required UserRepository users,
    required SessionStore session,
    FirebaseAuth? auth,
    Future<bool> Function()? online,
  })  : _users = users,
        _session = session,
        _authOverride = auth,
        _online = online ?? isOnline;

  final UserRepository _users;
  final SessionStore _session;
  final FirebaseAuth? _authOverride;
  final Future<bool> Function() _online;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  /// Signs in online when possible, otherwise against the local profile.
  Future<UserProfile> signIn(String email, String password) async {
    email = email.trim();
    if (email.isEmpty || password.isEmpty) {
      throw const AuthFailure('Please enter e-mail and password');
    }
    final profile = await _online()
        ? await _signInOnline(email, password)
        : await _signInOffline(email, password);
    await _session.save(email);
    return profile;
  }

  Future<UserProfile> _signInOnline(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e));
    }
    final profile = await _users.sync(email) ??
        UserProfile(email: email, birthday: DateTime(2000));
    // Keep the hash so the next offline login works.
    final withHash = profile.copyWith(passwordHash: hashPassword(password));
    await _users.local.upsert(withHash);
    return withHash;
  }

  Future<UserProfile> _signInOffline(String email, String password) async {
    final profile = await _users.localProfile(email);
    if (profile == null || profile.passwordHash != hashPassword(password)) {
      throw const AuthFailure('Invalid Email or Password');
    }
    return profile;
  }

  /// Reopens the last session without asking for the password.
  Future<UserProfile?> restoreSession() async {
    final email = await _session.currentUser();
    if (email == null) return null;
    return _users.localProfile(email);
  }

  Future<void> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String userName,
  }) async {
    if (email.isEmpty || password.isEmpty || userName.isEmpty) {
      throw const AuthFailure('All fields are required');
    }
    if (password != confirmPassword) {
      throw const AuthFailure('Passwords do not match');
    }
    if (!await _online()) {
      throw const AuthFailure('You need a connection to register');
    }
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e));
    }
    await _users.createRemote(
      email: email.trim(),
      userName: userName,
      passwordHash: hashPassword(password),
    );
    // Registration does not sign the user in; the login screen follows.
    await _auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e));
    }
  }

  Future<void> signOut() async {
    await _session.clear();
    try {
      await _auth.signOut();
    } catch (_) {}
  }

  /// Signs in again with the password. Firebase refuses to delete an
  /// account whose sign-in is not recent ('requires-recent-login').
  Future<void> reauthenticate(String email, String password) async {
    try {
      final current = _auth.currentUser;
      if (current != null && current.email == email) {
        await current.reauthenticateWithCredential(
            EmailAuthProvider.credential(email: email, password: password));
      } else {
        // Signed in offline: create the Firebase session now.
        await _auth.signInWithEmailAndPassword(email: email, password: password);
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e));
    }
  }

  /// Deletes the Firebase Authentication user. Call [reauthenticate] first
  /// and delete the user's data before this.
  Future<void> deleteAuthUser(String email) async {
    final user = _auth.currentUser;
    if (user == null || user.email != email) {
      throw const AuthFailure('Please log in again before deleting the account');
    }
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e));
    }
    await _session.clear();
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Invalid credential';
      case 'user-not-found':
        return 'No User Found for that Email';
      case 'wrong-password':
        return 'Wrong Password Provided by User';
      case 'weak-password':
        return 'Password provided is too weak';
      case 'email-already-in-use':
        return 'Account already exists';
      case 'invalid-email':
        return 'The e-mail address is not valid';
      default:
        return e.message ?? 'Something went wrong (${e.code})';
    }
  }
}

import 'package:shared_preferences/shared_preferences.dart';

/// Remembers who is signed in, so that the app can reopen the session and
/// the notification handlers (which may run while the app is closed) know
/// whose data to update.
class SessionStore {
  static const _key = 'session_user_email';

  Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload(); // values written by another isolate
    final value = prefs.getString(_key);
    return value == null || value.isEmpty ? null : value;
  }

  Future<void> save(String email) async =>
      (await SharedPreferences.getInstance()).setString(_key, email);

  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}

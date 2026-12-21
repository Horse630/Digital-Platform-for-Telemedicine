import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Signed-in account kept on this device.
///
/// PayPal leaves the website and later returns to it. The token has to
/// survive that reload, otherwise the person lands on the sign-in screen.
class SessionStore {
  const SessionStore._();

  static const usernameKey = 'session_username';
  static const roleKey = 'session_role';
  static const fullNameKey = 'session_full_name';
  static const tokenKey = 'session_token';

  static Future<SignedInUser?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString(usernameKey) ?? '';
      final role = prefs.getString(roleKey) ?? '';
      final fullName = prefs.getString(fullNameKey) ?? '';
      final token = prefs.getString(tokenKey) ?? '';
      if (username.isEmpty || role.isEmpty || fullName.isEmpty || token.isEmpty) {
        return null;
      }
      return SignedInUser(
        username: username,
        role: role,
        fullName: fullName,
        token: token,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(SignedInUser user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(usernameKey, user.username);
      await prefs.setString(roleKey, user.role);
      await prefs.setString(fullNameKey, user.fullName);
      await prefs.setString(tokenKey, user.token);
    } catch (_) {
      // A missing store must not block sign-in.
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(usernameKey);
      await prefs.remove(roleKey);
      await prefs.remove(fullNameKey);
      await prefs.remove(tokenKey);
    } catch (_) {
      // Logout still leaves the shell even if the store cannot be cleared.
    }
  }
}

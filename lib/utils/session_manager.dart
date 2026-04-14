import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String keyIsLogin = 'isLogin';
  static const String keyUserName = 'userName';
  static const String keyUserId = 'userId';
  static const String keyRole = 'role';

  static Future<void> saveLogin(
      int id, String name, String username, String role) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setBool(keyIsLogin, true);
    await pref.setInt(keyUserId, id);
    await pref.setString(keyUserName, name);
    await pref.setString(keyRole, role);
  }

  static Future<bool> isLoggedIn() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getBool(keyIsLogin) ?? false;
  }

  static Future<Map<String, String?>> getUserData() async {
    final pref = await SharedPreferences.getInstance();
    return {
      'name': pref.getString(keyUserName),
      'id': pref.getInt(keyUserId)?.toString(),
      'role': pref.getString(keyRole),
    };
  }

  static Future<void> logout() async {
    final pref = await SharedPreferences.getInstance();
    await pref.clear();
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class SessionPrefs {
  SessionPrefs(this._prefs);

  static const isLoginKey = 'isLogin';
  static const userIdKey = 'userId';

  final SharedPreferences _prefs;

  static Future<SessionPrefs> open() async {
    return SessionPrefs(await SharedPreferences.getInstance());
  }

  bool get isLogin => _prefs.getBool(isLoginKey) ?? false;

  int? get userId {
    final value = _prefs.getInt(userIdKey);
    if (value == null || value <= 0) {
      return null;
    }
    return value;
  }

  Future<void> saveSession({required int userId}) async {
    await _prefs.setBool(isLoginKey, true);
    await _prefs.setInt(userIdKey, userId);
  }

  Future<void> clear() async {
    await _prefs.remove(isLoginKey);
    await _prefs.remove(userIdKey);
  }
}

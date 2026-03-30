import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const String _keyNickname = 'user_nickname';
  static const String _keyAge = 'user_age';
  static const String _keyHaptic = 'haptic_enabled';

  static Future<bool> hasUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyNickname) && prefs.containsKey(_keyAge);
  }

  static Future<void> saveUserProfile({
    required String nickname,
    required int age,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNickname, nickname);
    await prefs.setInt(_keyAge, age);
  }

  static Future<String> getNickname() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNickname) ?? '';
  }

  static Future<int> getAge() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyAge) ?? 0;
  }

  static Future<bool> getHaptic() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHaptic) ?? true;
  }

  static Future<void> setHaptic(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHaptic, value);
  }

  static Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyNickname);
    await prefs.remove(_keyAge);
  }
}

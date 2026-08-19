import 'package:shared_preferences/shared_preferences.dart';
import 'user_scope.dart';

class UserPrefsService {
  static Future<bool> isOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(UserScope.key('onboarded')) ?? false;
  }

  static Future<void> setOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(UserScope.key('onboarded'), true);
  }

  static Future<void> saveBodyData({
    required double heightCm,
    required double weightKg,
    required String experience,
    required String goal,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(UserScope.key('height_cm'), heightCm);
    await prefs.setDouble(UserScope.key('weight_kg'), weightKg);
    await prefs.setString(UserScope.key('experience'), experience);
    await prefs.setString(UserScope.key('goal'), goal);
  }

  static Future<Map<String, dynamic>> getBodyData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'heightCm': prefs.getDouble(UserScope.key('height_cm')),
      'weightKg': prefs.getDouble(UserScope.key('weight_kg')),
      'experience': prefs.getString(UserScope.key('experience')),
      'goal': prefs.getString(UserScope.key('goal')),
    };
  }

  static Future<bool> getSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(UserScope.key('sound_enabled')) ?? true;
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(UserScope.key('sound_enabled'), enabled);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(UserScope.key('language')) ?? 'de';
  }

  static Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(UserScope.key('language'), lang);
  }
}
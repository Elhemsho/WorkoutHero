import '../../../core/supabase_kv.dart';

class UserPrefsService {
  static Future<bool> isOnboarded() async {
    return await SupabaseKV.getBool('onboarded') ?? false;
  }

  static Future<void> setOnboarded() async {
    await SupabaseKV.setBool('onboarded', true);
  }

  static Future<void> saveBodyData({
    required double heightCm,
    required double weightKg,
    required String experience,
    required String goal,
  }) async {
    await SupabaseKV.setDouble('height_cm', heightCm);
    await SupabaseKV.setDouble('weight_kg', weightKg);
    await SupabaseKV.setString('experience', experience);
    await SupabaseKV.setString('goal', goal);
  }

  static Future<Map<String, dynamic>> getBodyData() async {
    return {
      'heightCm': await SupabaseKV.getDouble('height_cm'),
      'weightKg': await SupabaseKV.getDouble('weight_kg'),
      'experience': await SupabaseKV.getString('experience'),
      'goal': await SupabaseKV.getString('goal'),
    };
  }

  static Future<bool> getSoundEnabled() async {
    return await SupabaseKV.getBool('sound_enabled') ?? true;
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    await SupabaseKV.setBool('sound_enabled', enabled);
  }
}
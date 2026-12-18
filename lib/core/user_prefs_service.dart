import 'supabase_kv.dart';

const genderOptions = ['Männlich', 'Weiblich', 'Divers'];

class UserPrefsService {
  static const defaultWeeklyGoal = 2;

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
    String? gender,
    int? weeklyGoal,
  }) async {
    await SupabaseKV.setDouble('height_cm', heightCm);
    await setWeight(weightKg);
    await SupabaseKV.setString('experience', experience);
    await SupabaseKV.setString('goal', goal);
    if (gender != null) await setGender(gender);
    if (weeklyGoal != null) await setWeeklyGoal(weeklyGoal);
  }

  static Future<Map<String, dynamic>> getBodyData() async {
    return {
      'heightCm': await SupabaseKV.getDouble('height_cm'),
      'weightKg': await SupabaseKV.getDouble('weight_kg'),
      'experience': await SupabaseKV.getString('experience'),
      'goal': await SupabaseKV.getString('goal'),
      'gender': await SupabaseKV.getString('gender'),
      'weeklyGoal': await getWeeklyGoal(),
    };
  }

  static Future<void> setHeight(double cm) => SupabaseKV.setDouble('height_cm', cm);
  static Future<void> setWeight(double kg) async {
    await SupabaseKV.setDouble('weight_kg', kg);
    await markWeightConfirmed();
  }

  /// Gewicht bestätigt/geändert → Erinnerung startet neu.
  static Future<void> markWeightConfirmed() => SupabaseKV.setString(
      'weight_updated_at', DateTime.now().toUtc().toIso8601String());

  /// true, wenn Gewicht seit ~2 Monaten nicht bestätigt wurde.
  /// Bestehende Accounts ohne Zeitstempel: jetzt starten, nicht sofort fragen.
  static Future<bool> isWeightCheckDue() async {
    final raw = await SupabaseKV.getString('weight_updated_at');
    final last = raw != null ? DateTime.tryParse(raw) : null;
    if (last == null) {
      await markWeightConfirmed();
      return false;
    }
    return DateTime.now().toUtc().difference(last).inDays >= 60;
  }

  // Einmalige Hinweise
  static Future<bool> getFlag(String key) async =>
      await SupabaseKV.getBool(key) ?? false;
  static Future<void> setFlag(String key) => SupabaseKV.setBool(key, true);

  // Erinnerungen (Standard: an)
  static Future<bool> getRemindersEnabled() async =>
      await SupabaseKV.getBool('reminders_enabled') ?? true;
  static Future<void> setRemindersEnabled(bool v) =>
      SupabaseKV.setBool('reminders_enabled', v);
  static Future<void> setGender(String g) => SupabaseKV.setString('gender', g);

  static Future<String?> getGender() => SupabaseKV.getString('gender');

  /// Trainings pro Woche (1–7). Bestehende Accounts ohne Wert: 2.
  static Future<int> getWeeklyGoal() async {
    return await SupabaseKV.getInt('weekly_goal') ?? defaultWeeklyGoal;
  }

  static Future<void> setWeeklyGoal(int goal) =>
      SupabaseKV.setInt('weekly_goal', goal.clamp(1, 7));

  static int suggestedWeeklyGoal(String experience) => switch (experience) {
        'Profi' => 4,
        'Fortgeschritten' => 3,
        _ => 2,
      };

  static Future<bool> getSoundEnabled() async {
    return await SupabaseKV.getBool('sound_enabled') ?? true;
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    await SupabaseKV.setBool('sound_enabled', enabled);
  }
}

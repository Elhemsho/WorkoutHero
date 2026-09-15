import 'package:shared_preferences/shared_preferences.dart';
import 'user_scope.dart';
import 'supabase_kv.dart';

class LocalToCloudMigration {
  static const _keysToMigrate = [
    'workout_plans',
    'workout_history',
    'total_xp',
    'recent_exercises',
    'onboarded',
    'height_cm',
    'weight_kg',
    'experience',
    'goal',
    'sound_enabled',
  ];

  static Future<void> migrateIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final flag = 'cloud_migrated_${UserScope.uid}';
    if (prefs.getBool(flag) ?? false) return;

    for (final key in _keysToMigrate) {
      final scopedKey = UserScope.key(key);
      if (!prefs.containsKey(scopedKey)) continue;

      final stringListVal = prefs.getStringList(scopedKey);
      if (stringListVal != null) {
        await SupabaseKV.setStringList(key, stringListVal);
        continue;
      }
      final intVal = prefs.getInt(scopedKey);
      if (intVal != null) {
        await SupabaseKV.setInt(key, intVal);
        continue;
      }
      final doubleVal = prefs.getDouble(scopedKey);
      if (doubleVal != null) {
        await SupabaseKV.setDouble(key, doubleVal);
        continue;
      }
      final stringVal = prefs.getString(scopedKey);
      if (stringVal != null) {
        await SupabaseKV.setString(key, stringVal);
        continue;
      }
      final boolVal = prefs.getBool(scopedKey);
      if (boolVal != null) {
        await SupabaseKV.setBool(key, boolVal);
      }
    }

    await prefs.setBool(flag, true);
  }
}
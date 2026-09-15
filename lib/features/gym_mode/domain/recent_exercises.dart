import 'exercise.dart';
import '../../../core/supabase_kv.dart';

class RecentExercisesService {
  static const _key = 'recent_exercises';
  static const _maxEntries = 5;

  static Future<List<Exercise>> getRecent() async {
    final raw = await SupabaseKV.getStringList(_key) ?? [];
    return raw.map((n) => Exercise.values.byName(n)).toList();
  }

  static Future<void> recordUsage(Exercise exercise) async {
    final raw = await SupabaseKV.getStringList(_key) ?? [];
    raw.remove(exercise.name);
    raw.insert(0, exercise.name);
    if (raw.length > _maxEntries) raw.removeRange(_maxEntries, raw.length);
    await SupabaseKV.setStringList(_key, raw);
  }
}
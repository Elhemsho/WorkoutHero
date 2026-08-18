import 'package:shared_preferences/shared_preferences.dart';
import 'exercise.dart';
import '../../../core/user_scope.dart';

class RecentExercisesService {
  static const _baseKey = 'recent_exercises';
  static const _maxEntries = 5;

  static Future<List<Exercise>> getRecent() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(UserScope.key(_baseKey)) ?? [];
    return raw.map((n) => Exercise.values.byName(n)).toList();
  }

  static Future<void> recordUsage(Exercise exercise) async {
    final prefs = await SharedPreferences.getInstance();
    final key = UserScope.key(_baseKey);
    final raw = prefs.getStringList(key) ?? [];
    raw.remove(exercise.name);
    raw.insert(0, exercise.name);
    if (raw.length > _maxEntries) raw.removeRange(_maxEntries, raw.length);
    await prefs.setStringList(key, raw);
  }
}
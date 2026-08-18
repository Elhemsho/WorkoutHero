import 'package:shared_preferences/shared_preferences.dart';
import 'user_scope.dart';

class DataMigration {
  static const _legacyExactKeys = [
    'workout_plans',
    'workout_history',
    'total_xp',
    'recent_exercises',
  ];

  static const _legacyPrefixes = [
    'highscore_',
  ];

  static bool _isExerciseConfigKey(String key) =>
      key.endsWith('_sets') ||
      key.endsWith('_weight') ||
      key.endsWith('_targetReps') ||
      key.endsWith('_restSeconds');

  static bool _isAlreadyScoped(String key) =>
      key.startsWith('${UserScope.uid}_');

  /// Kopiert Legacy-Daten einmalig in den aktuellen Account UND entfernt
  /// die Legacy-Keys danach, damit kein weiterer Account sie noch findet.
  static Future<void> migrateIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final migrationFlag = 'migrated_${UserScope.uid}';
    if (prefs.getBool(migrationFlag) ?? false) return;

    await _migrateAndDeleteAll(prefs);
    await prefs.setBool(migrationFlag, true);
  }

  /// Löscht übrig gebliebene Legacy-Keys, ohne erneut zu kopieren.
  /// Für den Fall, dass eine frühere Migration Daten kopiert, aber die
  /// Originale nicht gelöscht hat (alter Bug) -> holt das nach.
  static Future<int> cleanupOrphanedLegacyKeys() async {
    final prefs = await SharedPreferences.getInstance();
    var removed = 0;

    final allKeys = prefs.getKeys().toList();
    for (final key in allKeys) {
      if (_isAlreadyScoped(key)) continue;
      if (key.startsWith('migrated_')) continue;

      final isLegacy = _legacyExactKeys.contains(key) ||
          _legacyPrefixes.any((p) => key.startsWith(p)) ||
          _isExerciseConfigKey(key);

      if (isLegacy) {
        await prefs.remove(key);
        removed++;
      }
    }
    return removed;
  }

  static Future<void> _migrateAndDeleteAll(SharedPreferences prefs) async {
    for (final legacyKey in _legacyExactKeys) {
      await _copyThenDelete(prefs, legacyKey, UserScope.key(legacyKey));
    }

    final allKeys = prefs.getKeys().toList();
    for (final key in allKeys) {
      if (_isAlreadyScoped(key)) continue;
      final matchesPrefix = _legacyPrefixes.any((p) => key.startsWith(p));
      if (!matchesPrefix) continue;
      await _copyThenDelete(prefs, key, UserScope.key(key));
    }

    final allKeys2 = prefs.getKeys().toList();
    for (final key in allKeys2) {
      if (_isAlreadyScoped(key)) continue;
      if (!_isExerciseConfigKey(key)) continue;
      await _copyThenDelete(prefs, key, UserScope.key(key));
    }
  }

  static Future<void> _copyThenDelete(
      SharedPreferences prefs, String from, String to) async {
    if (!prefs.containsKey(from)) return;

    final stringListVal = prefs.getStringList(from);
    if (stringListVal != null) {
      await prefs.setStringList(to, stringListVal);
      await prefs.remove(from);
      return;
    }
    final intVal = prefs.getInt(from);
    if (intVal != null) {
      await prefs.setInt(to, intVal);
      await prefs.remove(from);
      return;
    }
    final doubleVal = prefs.getDouble(from);
    if (doubleVal != null) {
      await prefs.setDouble(to, doubleVal);
      await prefs.remove(from);
      return;
    }
    final stringVal = prefs.getString(from);
    if (stringVal != null) {
      await prefs.setString(to, stringVal);
      await prefs.remove(from);
      return;
    }
    final boolVal = prefs.getBool(from);
    if (boolVal != null) {
      await prefs.setBool(to, boolVal);
      await prefs.remove(from);
    }
  }
}
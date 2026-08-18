import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'exercise.dart';
import '../../../core/user_scope.dart';

class Highscore {
  final int totalReps;
  final Duration duration;

  const Highscore({required this.totalReps, required this.duration});

  Map<String, dynamic> toJson() =>
      {'totalReps': totalReps, 'durationMs': duration.inMilliseconds};

  factory Highscore.fromJson(Map<String, dynamic> json) => Highscore(
        totalReps: json['totalReps'] as int,
        duration: Duration(milliseconds: json['durationMs'] as int),
      );
}

class HighscoreService {
  static String _key(Exercise exercise, int sets, double weight) =>
      UserScope.key(
          'highscore_${exercise.name}_sets${sets}_w${weight.toStringAsFixed(2)}');

  static Future<Highscore?> getHighscore(
    Exercise exercise,
    int sets,
    double weight,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(exercise, sets, weight));
    if (raw == null) return null;
    return Highscore.fromJson(jsonDecode(raw));
  }

  /// Prüft ob ein neuer Rekord vorliegt und speichert ihn ggf.
  /// Gibt true zurück, wenn es ein neuer Rekord ist.
  static Future<bool> checkAndUpdate(
    Exercise exercise,
    int sets,
    double weight,
    int totalReps,
    Duration duration,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _key(exercise, sets, weight);
    final existingRaw = prefs.getString(key);

    var isNewRecord = false;
    if (existingRaw == null) {
      isNewRecord = true;
    } else {
      final existing = Highscore.fromJson(jsonDecode(existingRaw));
      if (totalReps > existing.totalReps ||
          (totalReps == existing.totalReps && duration < existing.duration)) {
        isNewRecord = true;
      }
    }

    if (isNewRecord) {
      final newScore = Highscore(totalReps: totalReps, duration: duration);
      await prefs.setString(key, jsonEncode(newScore.toJson()));
    }
    return isNewRecord;
  }

  /// Alle gespeicherten Highscores für eine Übung (alle Sätze/Gewichts-Kombis).
  static Future<List<({int sets, double weight, Highscore score})>>
      getAllForExercise(Exercise exercise) async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = UserScope.key('highscore_${exercise.name}_sets');
    final results = <({int sets, double weight, Highscore score})>[];

    for (final key in prefs.getKeys()) {
      if (!key.startsWith(prefix)) continue;
      final raw = prefs.getString(key);
      if (raw == null) continue;

      // Key-Format: <uid>_highscore_<exercise>_sets<N>_w<weight>
      final match = RegExp(r'_sets(\d+)_w([\d.]+)$').firstMatch(key);
      if (match == null) continue;

      final sets = int.parse(match.group(1)!);
      final weight = double.parse(match.group(2)!);
      results.add((
        sets: sets,
        weight: weight,
        score: Highscore.fromJson(jsonDecode(raw)),
      ));
    }

    results.sort((a, b) => b.score.totalReps.compareTo(a.score.totalReps));
    return results;
  }
}
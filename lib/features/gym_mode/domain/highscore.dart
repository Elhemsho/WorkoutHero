import 'package:supabase_flutter/supabase_flutter.dart';
import 'exercise.dart';

class Highscore {
  final int totalReps;
  final Duration duration;

  const Highscore({required this.totalReps, required this.duration});
}

class HighscoreEntry {
  final int sets;
  final double weight;
  final Highscore score;
  HighscoreEntry({required this.sets, required this.weight, required this.score});
}

class HighscoreService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<Highscore?> getHighscore(
    Exercise exercise,
    int sets,
    double weight,
  ) async {
    final res = await _client
        .from('highscores')
        .select()
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('exercise', exercise.name)
        .eq('sets', sets)
        .eq('weight', weight)
        .maybeSingle();

    if (res == null) return null;
    return Highscore(
      totalReps: res['total_reps'] as int,
      duration: Duration(milliseconds: res['duration_ms'] as int),
    );
  }

  /// Prüft ob ein neuer Rekord vorliegt (beste einzelne Satz-Leistung
  /// dieser Übung+Sätze+Gewicht-Kombination) und speichert ihn ggf.
  static Future<bool> checkAndUpdate(
    Exercise exercise,
    int sets,
    double weight,
    int totalReps,
    Duration duration,
  ) async {
    final existing = await getHighscore(exercise, sets, weight);

    var isNewRecord = false;
    if (existing == null) {
      isNewRecord = true;
    } else if (totalReps > existing.totalReps ||
        (totalReps == existing.totalReps && duration < existing.duration)) {
      isNewRecord = true;
    }

    if (isNewRecord) {
      await _client.from('highscores').upsert({
        'user_id': _client.auth.currentUser!.id,
        'exercise': exercise.name,
        'sets': sets,
        'weight': weight,
        'total_reps': totalReps,
        'duration_ms': duration.inMilliseconds,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,exercise,sets,weight');
    }
    return isNewRecord;
  }

  /// Alle gespeicherten Highscores für eine Übung (alle Sätze/Gewichts-Kombis),
  /// sortiert nach bester Leistung zuerst.
  static Future<List<HighscoreEntry>> getAllForExercise(Exercise exercise) async {
    final res = await _client
        .from('highscores')
        .select()
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('exercise', exercise.name)
        .order('total_reps', ascending: false);

    return (res as List)
        .map((row) => HighscoreEntry(
              sets: row['sets'] as int,
              weight: (row['weight'] as num).toDouble(),
              score: Highscore(
                totalReps: row['total_reps'] as int,
                duration: Duration(milliseconds: row['duration_ms'] as int),
              ),
            ))
        .toList();
  }
}
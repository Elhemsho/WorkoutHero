import 'package:supabase_flutter/supabase_flutter.dart';
import 'exercise.dart';
import 'exercise_tracking_config.dart';
import 'set_result.dart';

/// Highscore pro Übung + Gewicht:
/// - bestSetReps: meiste Reps in einem einzelnen Satz
///   (bei Übungen mit getrennten Armen, z.B. Curls: bester Arm)
/// - totalReps: alle Reps, die jemals mit diesem Gewicht gemacht wurden
class HighscoreEntry {
  final double weight;
  final int bestSetReps;
  final int totalReps;
  final DateTime? bestSetAt;

  HighscoreEntry({
    required this.weight,
    required this.bestSetReps,
    required this.totalReps,
    this.bestSetAt,
  });
}

class HighscoreService {
  static SupabaseClient get _client => Supabase.instance.client;

  static bool _isDual(Exercise exercise) =>
      trackingConfigs[exercise]?.mode == TrackingMode.dualIndependent;

  /// Reps eines Satzes, wie sie für den Highscore zählen.
  static int repsOfSet(Exercise exercise, SetResult s) => _isDual(exercise)
      ? (s.leftReps > s.rightReps ? s.leftReps : s.rightReps)
      : s.leftReps + s.rightReps;

  /// Speichert das Ergebnis einer Übung. Gibt true zurück, wenn der beste
  /// Satz ein neuer Rekord für dieses Gewicht ist.
  static Future<bool> recordResult(
    Exercise exercise,
    double weight,
    List<SetResult> sets,
  ) async {
    if (sets.isEmpty) return false;
    final bestSet =
        sets.map((s) => repsOfSet(exercise, s)).reduce((a, b) => a > b ? a : b);
    final total = sets.fold<int>(0, (sum, s) => sum + s.leftReps + s.rightReps);
    if (total == 0) return false;

    final res = await _client.rpc('record_exercise_result', params: {
      'p_exercise': exercise.name,
      'p_weight': weight,
      'p_best_set': bestSet,
      'p_total_reps': total,
    });
    return res == true;
  }

  /// Alle Highscores einer Übung, sortiert nach Gewicht (schwerstes zuerst).
  static Future<List<HighscoreEntry>> getAllForExercise(Exercise exercise) async {
    final res = await _client
        .from('highscores')
        .select()
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('exercise', exercise.name)
        .order('weight', ascending: false);

    return (res as List)
        .map((row) => HighscoreEntry(
              weight: (row['weight'] as num).toDouble(),
              bestSetReps: row['best_set_reps'] as int,
              totalReps: row['total_reps'] as int,
              bestSetAt: row['best_set_at'] != null
                  ? DateTime.parse(row['best_set_at'] as String).toLocal()
                  : null,
            ))
        .toList();
  }
}

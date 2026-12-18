import '../domain/set_result.dart';
import '../../../core/l10n.dart';

class WeightAdvice {
  final String message;
  final bool isIncrease;

  const WeightAdvice({required this.message, required this.isIncrease});
}

double _roundToPlate(double weight) => (weight / 1.25).round() * 1.25;

WeightAdvice? calculateWeightAdvice({
  required double currentWeight,
  required int targetReps,
  required List<SetResult> sets,
  bool isDual = false,
}) {
  if (sets.isEmpty) return null;

  // Zwei Seiten getrennt gezählt: die schwächere Seite zählt.
  // Sonst: alle Reps des Satzes (rightReps ist dann 0).
  final repsPerSet = sets
      .map((s) => isDual
          ? (s.leftReps < s.rightReps ? s.leftReps : s.rightReps)
          : s.leftReps + s.rightReps)
      .toList();
  final failedSets = repsPerSet.where((r) => r < targetReps).length;
  final bodyweightOnly = currentWeight <= 0;

  if (failedSets > 0) {
    if (bodyweightOnly) {
      final newTarget = (targetReps - 2).clamp(1, 999);
      return WeightAdvice(
        message:
            t('Du hast $failedSets von ${sets.length} Sätzen nicht ganz geschafft. '
            'Versuch es beim nächsten Mal mit weniger Wiederholungen (z.B. $newTarget).', 'You didn\'t quite finish $failedSets of ${sets.length} sets. ' 'Try fewer reps next time (e.g. $newTarget).'),
        isIncrease: false,
      );
    }
    var newWeight = currentWeight - (currentWeight * 0.10);
    newWeight = _roundToPlate(newWeight);
    if (newWeight >= currentWeight) newWeight = currentWeight - 1.25;
    if (newWeight < 0) newWeight = 0;
    return WeightAdvice(
      message:
          t('Du hast $failedSets von ${sets.length} Sätzen nicht ganz geschafft. '
          'Versuch es beim nächsten Mal mit weniger Gewicht (${newWeight.toStringAsFixed(1)} kg).', 'You didn\'t quite finish $failedSets of ${sets.length} sets. ' 'Try less weight next time (${newWeight.toStringAsFixed(1)} kg).'),
      isIncrease: false,
    );
  }

  final lastSetReps = repsPerSet.last;
  final bonusReps = lastSetReps - targetReps;

  if (bodyweightOnly) {
    if (lastSetReps >= 16) {
      return WeightAdvice(
        message:
            t('Starke Leistung! Ab so vielen Wiederholungen wird es Zeit für Zusatzgewicht — probier 2,5 kg beim nächsten Mal.', 'Great job! With this many reps it\'s time for extra weight — try 2.5 kg next time.'),
        isIncrease: true,
      );
    } else if (bonusReps >= 4) {
      final newTarget = targetReps + 4;
      return WeightAdvice(
        message:
            t('Gut gemacht! $bonusReps Reps über dem Ziel. Erhöh dein Ziel beim nächsten Mal auf $newTarget Wiederholungen.', 'Well done! $bonusReps reps above target. Raise your target to $newTarget reps next time.'),
        isIncrease: true,
      );
    }
    return null;
  }

  if (bonusReps >= 8) {
    final newWeight = _roundToPlate(currentWeight + 5);
    return WeightAdvice(
      message:
          t('Starke Leistung! $bonusReps Reps über dem Ziel im letzten Satz. '
          'Steiger dich auf ${newWeight.toStringAsFixed(1)} kg.', 'Great job! $bonusReps reps above target in the last set. ' 'Step up to ${newWeight.toStringAsFixed(1)} kg.'),
      isIncrease: true,
    );
  } else if (bonusReps >= 4) {
    final newWeight = _roundToPlate(currentWeight + 2.5);
    return WeightAdvice(
      message:
          t('Gut gemacht! $bonusReps Reps über dem Ziel. '
          'Probier beim nächsten Mal ${newWeight.toStringAsFixed(1)} kg.', 'Well done! $bonusReps reps above target. ' 'Try ${newWeight.toStringAsFixed(1)} kg next time.'),
      isIncrease: true,
    );
  }

  return null;
}
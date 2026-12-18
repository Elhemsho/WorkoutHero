import 'exercise.dart';
import '../../../core/l10n.dart';

class SetResult {
  final int leftReps;
  final int rightReps;
  final Duration duration;

  const SetResult({
    required this.leftReps,
    required this.rightReps,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
        'leftReps': leftReps,
        'rightReps': rightReps,
        'durationMs': duration.inMilliseconds,
      };

  factory SetResult.fromJson(Map<String, dynamic> json) => SetResult(
        leftReps: json['leftReps'] as int,
        rightReps: json['rightReps'] as int,
        duration: Duration(milliseconds: json['durationMs'] as int),
      );
}

/// Summe der echten Wiederholungen (Zeitübungen zählen nicht mit).
int countedReps(Exercise exercise, Iterable<SetResult> sets) => exercise.isTimed
    ? 0
    : sets.fold<int>(0, (s, r) => s + r.leftReps + r.rightReps);

/// "1:30" bzw. "45 s"
String formatSeconds(int seconds) => seconds >= 60
    ? '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')} min'
    : '$seconds s';

/// Wert eines Satzes/einer Summe passend zur Übung anzeigen.
String formatAmount(Exercise exercise, int value) =>
    exercise.isTimed ? formatSeconds(value) : '$value ${t('Wdh.', 'reps')}';

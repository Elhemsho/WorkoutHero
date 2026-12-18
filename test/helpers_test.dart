import 'package:flutter_test/flutter_test.dart';
import 'package:aeterna_gauntlet/core/l10n.dart';
import 'package:aeterna_gauntlet/features/gym_mode/domain/exercise.dart';
import 'package:aeterna_gauntlet/features/gym_mode/domain/set_result.dart';
import 'package:aeterna_gauntlet/features/gym_mode/domain/weight_advisor.dart';

void main() {
  test('formatSeconds', () {
    expect(formatSeconds(45), '45 s');
    expect(formatSeconds(90), '1:30 min');
  });

  test('Plank ist Zeitübung und zählt nicht als Reps', () {
    expect(Exercise.plank.isTimed, isTrue);
    expect(Exercise.squats.isTimed, isFalse);
    const sets = [SetResult(leftReps: 60, rightReps: 0, duration: Duration(seconds: 60))];
    expect(countedReps(Exercise.plank, sets), 0);
    expect(countedReps(Exercise.squats, sets), 60);
  });

  test('Gespeicherte Werte übersetzen', () {
    L10n.lang.value = 'en';
    expect(L10n.value('Männlich'), 'Male');
    L10n.lang.value = 'de';
    expect(L10n.value('Männlich'), 'Männlich');
  });

  test('Gewichtsempfehlung: alle Sätze geschafft → kein "nicht geschafft"', () {
    const sets = [
      SetResult(leftReps: 12, rightReps: 0, duration: Duration(seconds: 30)),
      SetResult(leftReps: 12, rightReps: 0, duration: Duration(seconds: 30)),
    ];
    final a = calculateWeightAdvice(currentWeight: 20, targetReps: 12, sets: sets);
    expect(a == null || a.isIncrease, isTrue);
  });
}

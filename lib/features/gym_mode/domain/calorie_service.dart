import 'exercise.dart';

class CalorieService {
  // MET-Werte (Belastungsintensität) pro Übung — Richtwerte für Kraft-/Bodyweight-Training
  static double _metFor(Exercise exercise) {
    if (exercise.equipmentType == EquipmentType.bodyweight) return 8.0;
    if (exercise.muscleWeights.any((w) =>
        w.group == MuscleGroup.frontThigh ||
        w.group == MuscleGroup.backThigh ||
        w.group == MuscleGroup.glutes ||
        w.group == MuscleGroup.back)) {
      return 6.0; // große Muskelgruppen, z.B. Squats, Deadlift, Rudern
    }
    return 4.0; // kleinere Muskelgruppen, z.B. Curls, Extensions
  }

  // Geschätzte Sekunden pro Wiederholung, je nach Übungstyp
  static double _secondsPerRep(Exercise exercise) {
    if (exercise.equipmentType == EquipmentType.bodyweight) return 2.5;
    return 3.0;
  }

  static int estimateCalories({
    required Exercise exercise,
    required int totalReps,
    required double weightKg,
    required double heightCm,
  }) {
    if (totalReps <= 0 || weightKg <= 0) return 0;

    final met = _metFor(exercise);
    final minutes = totalReps * _secondsPerRep(exercise) / 60;
    // leichte Anpassung an die Körpergröße (grobe Näherung der Körperoberfläche)
    final heightFactor = (heightCm / 175).clamp(0.9, 1.15);

    final kcal = met * 3.5 * weightKg / 200 * minutes * heightFactor;
    return kcal.round();
  }
}
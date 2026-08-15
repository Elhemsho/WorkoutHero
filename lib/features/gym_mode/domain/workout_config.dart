import 'exercise.dart';

class WorkoutConfig {
  final Exercise exercise;
  final int sets;
  final double weightKg;
  final int targetReps;
  final int restSeconds;

  const WorkoutConfig({
    required this.exercise,
    required this.sets,
    required this.weightKg,
    required this.targetReps,
    required this.restSeconds,
  });
}
import 'exercise.dart';
import 'set_result.dart';

class WorkoutSession {
  List<Exercise> exercises;
  int currentIndex;
  Map<Exercise, List<SetResult>> results;
  Map<Exercise, int> targetReps;
  String? planId;   // NEU
  String? planName; // NEU: Snapshot, falls Plan später gelöscht wird

  WorkoutSession({
    required this.exercises,
    this.currentIndex = 0,
    Map<Exercise, List<SetResult>>? results,
    Map<Exercise, int>? targetReps,
    this.planId,
    this.planName,
  })  : results = results ?? {},
        targetReps = targetReps ?? {};

  Exercise get current => exercises[currentIndex];
  bool get hasNext => currentIndex < exercises.length - 1;
  Exercise? get next => hasNext ? exercises[currentIndex + 1] : null;

  WorkoutSession advanced() => WorkoutSession(
        exercises: exercises,
        currentIndex: currentIndex + 1,
        results: results,
        targetReps: targetReps,
        planId: planId,
        planName: planName,
      );
}
import 'exercise.dart';
import 'set_result.dart';

class WorkoutSession {
  List<Exercise> exercises;
  int currentIndex;
  Map<Exercise, List<SetResult>> results;
  Map<Exercise, int> targetReps;
  Map<Exercise, int> earnedXp; // NEU
  String? planId;
  String? planName;

  WorkoutSession({
    required this.exercises,
    this.currentIndex = 0,
    Map<Exercise, List<SetResult>>? results,
    Map<Exercise, int>? targetReps,
    Map<Exercise, int>? earnedXp,
    this.planId,
    this.planName,
  })  : results = results ?? {},
        targetReps = targetReps ?? {},
        earnedXp = earnedXp ?? {};

  Exercise get current => exercises[currentIndex];
  bool get hasNext => currentIndex < exercises.length - 1;
  Exercise? get next => hasNext ? exercises[currentIndex + 1] : null;

  WorkoutSession advanced() => WorkoutSession(
        exercises: exercises,
        currentIndex: currentIndex + 1,
        results: results,
        targetReps: targetReps,
        earnedXp: earnedXp,
        planId: planId,
        planName: planName,
      );
}
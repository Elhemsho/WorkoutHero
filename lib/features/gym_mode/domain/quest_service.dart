import 'workout_history.dart';

enum QuestPeriod { week, month }

class Quest {
  final String title;
  final String reward;
  final int rewardXp;
  final int target;
  final QuestPeriod period;
  final int Function(List<WorkoutHistoryEntry> entries) progressFn;

  const Quest({
    required this.title,
    required this.reward,
    required this.rewardXp,
    required this.target,
    required this.period,
    required this.progressFn,
  });
}

int _completedPlans(List<WorkoutHistoryEntry> entries) => entries
    .where((e) =>
        e.planExercises.isNotEmpty &&
        e.results.length >= e.planExercises.length)
    .length;

int _reps(List<WorkoutHistoryEntry> entries) =>
    entries.fold<int>(0, (sum, e) => sum + e.totalReps);

final List<Quest> weeklyQuests = [
  Quest(
    title: '3 Trainings diese Woche',
    reward: '+50 XP',
    rewardXp: 50,
    target: 3,
    period: QuestPeriod.week,
    progressFn: (entries) => entries.length,
  ),
  Quest(
    title: '1 Trainingsplan komplett abschließen',
    reward: '+30 XP',
    rewardXp: 30,
    target: 1,
    period: QuestPeriod.week,
    progressFn: _completedPlans,
  ),
  Quest(
    title: '150 Reps insgesamt sammeln',
    reward: '+40 XP',
    rewardXp: 40,
    target: 150,
    period: QuestPeriod.week,
    progressFn: _reps,
  ),
];

final List<Quest> monthlyQuests = [
  Quest(
    title: '8 Trainings diesen Monat',
    reward: '+150 XP',
    rewardXp: 150,
    target: 8,
    period: QuestPeriod.month,
    progressFn: (entries) => entries.length,
  ),
  Quest(
    title: '4 Trainingspläne komplett abschließen',
    reward: '+100 XP',
    rewardXp: 100,
    target: 4,
    period: QuestPeriod.month,
    progressFn: _completedPlans,
  ),
  Quest(
    title: '600 Reps insgesamt sammeln',
    reward: '+120 XP',
    rewardXp: 120,
    target: 600,
    period: QuestPeriod.month,
    progressFn: _reps,
  ),
];

DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

/// Nur Trainingsplan-Einträge dieser Woche (Mo–So).
List<WorkoutHistoryEntry> thisWeekPlanEntries(List<WorkoutHistoryEntry> all) {
  final monday = mondayOf(DateTime.now());
  final nextMonday = monday.add(const Duration(days: 7));
  return all
      .where((e) =>
          e.planId != null &&
          !e.date.isBefore(monday) &&
          e.date.isBefore(nextMonday))
      .toList();
}

List<WorkoutHistoryEntry> thisMonthPlanEntries(List<WorkoutHistoryEntry> all) {
  final now = DateTime.now();
  return all
      .where((e) =>
          e.planId != null &&
          e.date.year == now.year &&
          e.date.month == now.month)
      .toList();
}

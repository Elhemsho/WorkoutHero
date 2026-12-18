import 'workout_history.dart';
import '../../../core/l10n.dart';

enum QuestPeriod { week, month }

class Quest {
  /// Fester (deutscher) Schlüssel für die XP-Vergabe – unabhängig von der Sprache.
  final String id;
  final String title;
  final String reward;
  final int rewardXp;
  final int target;
  final QuestPeriod period;
  final int Function(List<WorkoutHistoryEntry> entries) progressFn;

  const Quest({
    required this.id,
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

List<Quest> get weeklyQuests => [
  Quest(
    id: '3 Trainings diese Woche',
    title: t('3 Trainings diese Woche', '3 workouts this week'),
    reward: '+50 XP',
    rewardXp: 50,
    target: 3,
    period: QuestPeriod.week,
    progressFn: (entries) => entries.length,
  ),
  Quest(
    id: '1 Trainingsplan komplett abschließen',
    title: t('1 Trainingsplan komplett abschließen', 'Complete 1 workout plan'),
    reward: '+30 XP',
    rewardXp: 30,
    target: 1,
    period: QuestPeriod.week,
    progressFn: _completedPlans,
  ),
  Quest(
    id: '150 Reps insgesamt sammeln',
    title: t('150 Reps insgesamt sammeln', 'Collect 150 reps in total'),
    reward: '+40 XP',
    rewardXp: 40,
    target: 150,
    period: QuestPeriod.week,
    progressFn: _reps,
  ),
];

List<Quest> get monthlyQuests => [
  Quest(
    id: '8 Trainings diesen Monat',
    title: t('8 Trainings diesen Monat', '8 workouts this month'),
    reward: '+150 XP',
    rewardXp: 150,
    target: 8,
    period: QuestPeriod.month,
    progressFn: (entries) => entries.length,
  ),
  Quest(
    id: '4 Trainingspläne komplett abschließen',
    title: t('4 Trainingspläne komplett abschließen', 'Complete 4 workout plans'),
    reward: '+100 XP',
    rewardXp: 100,
    target: 4,
    period: QuestPeriod.month,
    progressFn: _completedPlans,
  ),
  Quest(
    id: '600 Reps insgesamt sammeln',
    title: t('600 Reps insgesamt sammeln', 'Collect 600 reps in total'),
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

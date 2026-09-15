import 'exercise.dart';
import 'workout_history.dart';
import 'package:flutter/material.dart';

class BadgeTier {
  final String label;
  final int threshold;
  const BadgeTier(this.label, this.threshold);
}

class BadgeProgress {
  final String currentTier; // null wenn noch keine Stufe erreicht
  final int currentValue;
  final BadgeTier? nextTier;
  BadgeProgress({required this.currentTier, required this.currentValue, this.nextTier});
}

class BadgeDef {
  final String id;
  final String title;
  final String description; // NEU
  final IconData icon;
  final List<BadgeTier> tiers;
  final int Function(List<WorkoutHistoryEntry> history) valueFn;

  const BadgeDef({
    required this.id,
    required this.title,
    required this.description, // NEU
    required this.icon,
    required this.tiers,
    required this.valueFn,
  });
  // evaluate() bleibt unverändert
  BadgeProgress evaluate(List<WorkoutHistoryEntry> history) {
    final value = valueFn(history);
    String? current;
    BadgeTier? next;
    for (final tier in tiers) {
      if (value >= tier.threshold) {
        current = tier.label;
      } else {
        next = tier;
        break;
      }
    }
    return BadgeProgress(currentTier: current ?? '', currentValue: value, nextTier: next);
  }
}

int _repsFor(List<WorkoutHistoryEntry> history, Exercise exercise) {
  var total = 0;
  for (final entry in history) {
    final sets = entry.results[exercise];
    if (sets == null) continue;
    total += sets.fold<int>(0, (s, r) => s + r.leftReps + r.rightReps);
  }
  return total;
}

const _repTrackedExercises = [Exercise.pushups, Exercise.squats, Exercise.bicepCurls];

int _totalRepsAcross(List<WorkoutHistoryEntry> history, List<Exercise> exercises) {
  var total = 0;
  for (final e in exercises) {
    total += _repsFor(history, e);
  }
  return total;
}

DateTime _mondayOf(DateTime d) => DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

int _maxWeekStreak(List<WorkoutHistoryEntry> history) {
  if (history.isEmpty) return 0;
  final weeks = history.map((e) => _mondayOf(e.date)).toSet().toList()..sort();
  var best = 1;
  var current = 1;
  for (var i = 1; i < weeks.length; i++) {
    final diff = weeks[i].difference(weeks[i - 1]).inDays;
    if (diff == 7) {
      current++;
    } else {
      current = 1;
    }
    if (current > best) best = current;
  }
  return best;
}

bool _hasNightOwlWorkout(List<WorkoutHistoryEntry> history) {
  return history.any((e) {
    final hour = e.date.hour;
    return hour >= 23 || hour < 2;
  });
}

bool _hasEarlyBirdWorkout(List<WorkoutHistoryEntry> history) {
  return history.any((e) => e.date.hour < 8);
}

int _allroundedExerciseCount(List<WorkoutHistoryEntry> history) {
  final done = <Exercise>{};
  for (final entry in history) {
    done.addAll(entry.results.keys);
  }
  return done.length;
}

int _longestSessionMinutes(List<WorkoutHistoryEntry> history) {
  if (history.isEmpty) return 0;
  return history
      .map((e) => e.totalDuration.inMinutes)
      .reduce((a, b) => a > b ? a : b);
}

final List<BadgeDef> badgeDefs = [
  BadgeDef(
    id: 'pushup_reps',
    title: 'Liegestütz-Legende',
    description: 'Mach insgesamt so viele Push-up-Wiederholungen wie möglich.',
    icon: Icons.self_improvement, // NEU: eigenes, besseres Icon
    tiers: const [BadgeTier('Bronze', 100), BadgeTier('Silber', 1000), BadgeTier('Gold', 10000)],
    valueFn: (h) => _repsFor(h, Exercise.pushups),
  ),
  BadgeDef(
    id: 'squat_reps',
    title: 'Squat-Meister',
    description: 'Mach insgesamt so viele Squat-Wiederholungen wie möglich.',
    icon: Icons.accessibility_new,
    tiers: const [BadgeTier('Bronze', 100), BadgeTier('Silber', 1000), BadgeTier('Gold', 10000)],
    valueFn: (h) => _repsFor(h, Exercise.squats),
  ),
  BadgeDef(
    id: 'total_reps_all',
    title: 'Rep-Champion',
    description: 'Sammle insgesamt so viele Wiederholungen wie möglich, über alle trackbaren Übungen hinweg.',
    icon: Icons.fitness_center, // war vorher bei Push-ups, jetzt hier
    tiers: [
      BadgeTier('Bronze', 100 * _repTrackedExercises.length),
      BadgeTier('Silber', 1000 * _repTrackedExercises.length),
      BadgeTier('Gold', 10000 * _repTrackedExercises.length),
    ],
    valueFn: (h) => _totalRepsAcross(h, _repTrackedExercises),
  ),
  BadgeDef(
    id: 'streak',
    title: 'Durchhaltevermögen',
    description: 'Trainiere in aufeinanderfolgenden Wochen, ohne eine Woche auszulassen. Die Zahl zählt deine längste zusammenhängende Wochen-Serie.',
    icon: Icons.local_fire_department,
    tiers: const [
      BadgeTier('Bronze', 5),
      BadgeTier('Silber', 13),
      BadgeTier('Gold', 26),
      BadgeTier('Platin', 52),
    ],
    valueFn: (h) => _maxWeekStreak(h),
  ),
  BadgeDef(
    id: 'workouts_done',
    title: 'Trainings-Routine',
    description: 'Schließe insgesamt so viele komplette Trainingspläne ab wie möglich.',
    icon: Icons.event_available,
    tiers: const [BadgeTier('Bronze', 10), BadgeTier('Silber', 25), BadgeTier('Gold', 50)],
    valueFn: (h) => h.length,
  ),
  BadgeDef(
    id: 'night_owl',
    title: 'Nachteule',
    description: 'Schließe ein einziges Training zwischen 23:00 und 2:00 Uhr nachts ab, um dieses Badge freizuschalten.',
    icon: Icons.nightlight_round,
    tiers: const [BadgeTier('Freigeschaltet', 1)],
    valueFn: (h) => _hasNightOwlWorkout(h) ? 1 : 0,
  ),
  BadgeDef(
    id: 'early_bird',
    title: 'Frühaufsteher',
    description: 'Schließe ein Training vor 8:00 Uhr morgens ab, um dieses Badge freizuschalten.',
    icon: Icons.wb_sunny_outlined,
    tiers: const [BadgeTier('Freigeschaltet', 1)],
    valueFn: (h) => _hasEarlyBirdWorkout(h) ? 1 : 0,
  ),
  BadgeDef(
    id: 'allrounder',
    title: 'Allrounder',
    description: 'Trainiere jede verfügbare Übung mindestens einmal.',
    icon: Icons.grid_view,
    tiers: [BadgeTier('Gold', Exercise.values.length)],
    valueFn: (h) => _allroundedExerciseCount(h),
  ),
  BadgeDef(
    id: 'endurance',
    title: 'Ausdauer',
    description: 'Absolviere ein einzelnes Training möglichst lange am Stück.',
    icon: Icons.timer_outlined,
    tiers: const [BadgeTier('Bronze', 30), BadgeTier('Silber', 45), BadgeTier('Gold', 60)],
    valueFn: (h) => _longestSessionMinutes(h),
  ),
];
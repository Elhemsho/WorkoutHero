import 'exercise.dart';
import 'workout_history.dart';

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
  final List<BadgeTier> tiers;
  final int Function(List<WorkoutHistoryEntry> history) valueFn;

  const BadgeDef({
    required this.id,
    required this.title,
    required this.description, // NEU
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

final List<BadgeDef> badgeDefs = [
  BadgeDef(
    id: 'pushup_reps',
    title: 'Liegestütz-Legende',
    description: 'Mach insgesamt so viele Push-up-Wiederholungen wie möglich.',
    tiers: const [BadgeTier('Bronze', 100), BadgeTier('Silber', 1000), BadgeTier('Gold', 10000)],
    valueFn: (h) => _repsFor(h, Exercise.pushups),
  ),
  BadgeDef(
    id: 'squat_reps',
    title: 'Squat-Meister',
    description: 'Mach insgesamt so viele Squat-Wiederholungen wie möglich.',
    tiers: const [BadgeTier('Bronze', 100), BadgeTier('Silber', 1000), BadgeTier('Gold', 10000)],
    valueFn: (h) => _repsFor(h, Exercise.squats),
  ),
  BadgeDef(
    id: 'curl_reps',
    title: 'Bizeps-Champion',
    description: 'Mach insgesamt so viele Bicep-Curl-Wiederholungen wie möglich.',
    tiers: const [BadgeTier('Bronze', 100), BadgeTier('Silber', 1000), BadgeTier('Gold', 10000)],
    valueFn: (h) => _repsFor(h, Exercise.bicepCurls),
  ),
  BadgeDef(
    id: 'streak',
    title: 'Durchhaltevermögen',
    description: 'Trainiere in aufeinanderfolgenden Wochen, ohne eine Woche auszulassen. Die Zahl zählt deine längste zusammenhängende Wochen-Serie.',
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
    tiers: const [BadgeTier('Bronze', 10), BadgeTier('Silber', 25), BadgeTier('Gold', 50)],
    valueFn: (h) => h.length,
  ),
  BadgeDef(
    id: 'night_owl',
    title: 'Nachteule',
    description: 'Schließe ein einziges Training zwischen 23:00 und 2:00 Uhr nachts ab, um dieses Badge freizuschalten.',
    tiers: const [BadgeTier('Freigeschaltet', 1)],
    valueFn: (h) => _hasNightOwlWorkout(h) ? 1 : 0,
  ),
];
import 'package:flutter/material.dart';
import '../../domain/workout_session.dart';
import '../../domain/exercise.dart';
import '../../domain/set_result.dart';
import '../../domain/workout_history.dart';
import '../../domain/xp_service.dart';
import '../../domain/level_up_notifier.dart';
import '../../domain/calorie_service.dart';
import '../../../../core/user_prefs_service.dart';

enum _ExStatus { done, partial, notDone }

class PlanSummaryScreen extends StatefulWidget {
  final List<Exercise> exercises;
  final Map<Exercise, List<SetResult>> results;
  final Map<Exercise, int> targetReps;
  final Map<Exercise, int> earnedXp;
  final bool saveToHistory;
  final bool showXpSummary;
  final String? planId;
  final String? planName;
  final int? storedCalories; // NEU: für den Anzeige-Modus (.history)

  const PlanSummaryScreen._({
    required this.exercises,
    required this.results,
    required this.targetReps,
    required this.earnedXp,
    required this.saveToHistory,
    required this.showXpSummary,
    this.planId,
    this.planName,
    this.storedCalories,
  });

  factory PlanSummaryScreen.live({required WorkoutSession session}) =>
      PlanSummaryScreen._(
        exercises: session.exercises,
        results: session.results,
        targetReps: session.targetReps,
        earnedXp: session.earnedXp,
        saveToHistory: true,
        showXpSummary: true,
        planId: session.planId,
        planName: session.planName,
      );

  factory PlanSummaryScreen.history({
    required WorkoutHistoryEntry entry,
    required String displayName,
  }) =>
      PlanSummaryScreen._(
        exercises: entry.planExercises.isNotEmpty
            ? entry.planExercises
            : entry.results.keys.toList(),
        results: entry.results,
        targetReps: entry.targetReps,
        earnedXp: const {},
        saveToHistory: false,
        showXpSummary: false,
        planId: entry.planId,
        planName: displayName,
        storedCalories: entry.caloriesBurned, // NEU
      );

  @override
  State<PlanSummaryScreen> createState() => _PlanSummaryScreenState();
}

class _PlanSummaryScreenState extends State<PlanSummaryScreen> {
  int _bonusXp = 0;
  bool _bonusChecked = false;
  int? _totalCalories;

  @override
  void initState() {
    super.initState();
    if (widget.saveToHistory) {
      _computeCaloriesAndSave();
      _awardCompletionBonus();
    } else {
      _totalCalories = widget.storedCalories; // NEU: historischer Wert, nicht neu berechnet
    }
  }

  Future<void> _computeCaloriesAndSave() async {
    try {
      final body = await UserPrefsService.getBodyData();
      final heightCm = body['heightCm'] as double?;
      final weightKg = body['weightKg'] as double?;

      int? calories;
      if (heightCm != null && weightKg != null) {
        var total = 0;
        for (final entry in widget.results.entries) {
          final reps =
              entry.value.fold<int>(0, (s, r) => s + r.leftReps + r.rightReps);
          total += CalorieService.estimateCalories(
            exercise: entry.key,
            totalReps: reps,
            weightKg: weightKg,
            heightCm: heightCm,
          );
        }
        calories = total;
      }

      if (mounted) setState(() => _totalCalories = calories);
      await _saveHistory(calories);
    } catch (e, st) {
      debugPrint('FEHLER beim Berechnen/Speichern der Kalorien: $e\n$st');
      await _saveHistory(null);
    }
  }

  Future<void> _saveHistory(int? calories) async {
    if (widget.results.isEmpty) return;
    try {
      await WorkoutHistoryService.add(WorkoutHistoryEntry(
        date: DateTime.now(),
        planId: widget.planId,
        planName: widget.planName,
        planExercises: widget.exercises,
        results: widget.results,
        targetReps: widget.targetReps,
        caloriesBurned: calories, // NEU
      ));
    } catch (e, st) {
      debugPrint('FEHLER beim Speichern der Plan-Historie: $e\n$st');
    }
  }

  Future<void> _awardCompletionBonus() async {
    final allDone = widget.exercises.every((e) => widget.results.containsKey(e));
    if (!allDone) {
      setState(() => _bonusChecked = true);
      return;
    }
    try {
      const bonus = 25;
      final result = await XpService.addXp(bonus);
      if (mounted) {
        setState(() {
          _bonusXp = bonus;
          _bonusChecked = true;
        });
      }
      if (result.leveledUp) LevelUpNotifier.trigger(result.newLevel);
    } catch (e, st) {
      debugPrint('FEHLER beim Vergeben des Bonus: $e\n$st');
      if (mounted) setState(() => _bonusChecked = true);
    }
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  _ExStatus _statusFor(Exercise exercise) {
    final sets = widget.results[exercise];
    if (sets == null || sets.isEmpty) return _ExStatus.notDone;
    final target = widget.targetReps[exercise] ?? 0;
    final allReached = sets.every((s) => s.leftReps + s.rightReps >= target);
    return allReached ? _ExStatus.done : _ExStatus.partial;
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = widget.results.keys.length;
    final totalReps = widget.results.values.fold<int>(
        0,
        (sum, sets) =>
            sum + sets.fold<int>(0, (s, r) => s + r.leftReps + r.rightReps));
    final totalDuration = widget.results.values.fold<Duration>(
        Duration.zero,
        (sum, sets) =>
            sum + sets.fold<Duration>(Duration.zero, (d, r) => d + r.duration));
    final totalEarnedXp =
        widget.earnedXp.values.fold<int>(0, (sum, xp) => sum + xp) + _bonusXp;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: widget.saveToHistory
          ? null
          : AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      const Icon(Icons.emoji_events,
                          color: Colors.cyanAccent, size: 52),
                      const SizedBox(height: 10),
                      Text(
                        widget.saveToHistory
                            ? 'Trainingsplan abgeschlossen'
                            : widget.planName ?? 'Trainingsplan',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      if (widget.showXpSummary && _bonusChecked && totalEarnedXp > 0) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF17171F),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: Colors.cyanAccent.withValues(alpha: 0.4)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.bolt,
                                      color: Colors.cyanAccent, size: 18),
                                  const SizedBox(width: 6),
                                  Text('+$totalEarnedXp XP insgesamt',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                ],
                              ),
                              if (_bonusXp > 0) ...[
                                const SizedBox(height: 4),
                                Text('davon +$_bonusXp Bonus für kompletten Plan',
                                    style: const TextStyle(
                                        color: Colors.white38, fontSize: 11)),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _StatBox(
                              label: 'ÜBUNGEN',
                              value: '$doneCount/${widget.exercises.length}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatBox(
                                label: 'REPS GESAMT', value: '$totalReps'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _StatBox(
                        label: 'GESAMTDAUER',
                        value: _format(totalDuration),
                      ),
                      if (_totalCalories != null) ...[
                        const SizedBox(height: 12),
                        _StatBox(
                          label: 'KALORIEN',
                          value: '~$_totalCalories kcal',
                        ),
                      ],
                      const SizedBox(height: 24),
                      for (final exercise in widget.exercises) ...[
                        _ExerciseResultTile(
                          exercise: exercise,
                          sets: widget.results[exercise],
                          status: _statusFor(exercise),
                          earnedXp: widget.earnedXp[exercise],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => widget.saveToHistory
                      ? Navigator.of(context).popUntil((r) => r.isFirst)
                      : Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8E2DE2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Fertig',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseResultTile extends StatelessWidget {
  final Exercise exercise;
  final List<SetResult>? sets;
  final _ExStatus status;
  final int? earnedXp;

  const _ExerciseResultTile({
    required this.exercise,
    required this.sets,
    required this.status,
    this.earnedXp,
  });

  @override
  Widget build(BuildContext context) {
    final totalReps = sets != null
        ? sets!.fold<int>(0, (s, r) => s + r.leftReps + r.rightReps)
        : 0;

    final (icon, color) = switch (status) {
      _ExStatus.done => (Icons.check_circle, Colors.green),
      _ExStatus.partial => (Icons.error, Colors.orange),
      _ExStatus.notDone => (Icons.cancel, Colors.redAccent),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.label,
                  style: TextStyle(
                    color: status == _ExStatus.notDone
                        ? Colors.white38
                        : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  status == _ExStatus.notDone
                      ? 'Nicht trainiert'
                      : '${sets!.length} Sätze · $totalReps Reps'
                          '${status == _ExStatus.partial ? " · Ziel nicht erreicht" : ""}',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          if (earnedXp != null)
            Text('+$earnedXp XP',
                style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 12)),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white38, fontSize: 10, letterSpacing: 1)),
        ],
      ),
    );
  }
}
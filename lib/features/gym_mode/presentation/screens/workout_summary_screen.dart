import 'package:flutter/material.dart';
import '../../domain/workout_config.dart';
import '../../domain/set_result.dart';
import '../../domain/weight_advisor.dart';
import '../../domain/highscore.dart';
import '../../domain/workout_session.dart';
import '../../domain/workout_history.dart';
import '../../domain/exercise_tracking_config.dart';
import '../../domain/xp_service.dart';
import '../../domain/level_up_notifier.dart';
import 'plan_progress_screen.dart';
import 'plan_summary_screen.dart';

class WorkoutSummaryScreen extends StatefulWidget {
  final WorkoutConfig config;
  final List<SetResult> completedSets;
  final Duration totalElapsed;
  final WorkoutSession? session;

  const WorkoutSummaryScreen({
    super.key,
    required this.config,
    required this.completedSets,
    required this.totalElapsed,
    this.session,
  });

  @override
  State<WorkoutSummaryScreen> createState() => _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends State<WorkoutSummaryScreen> {
  bool _checkedHighscore = false;
  bool _isNewRecord = false;
  int _earnedXp = 0;
  bool _xpAwarded = false;

  @override
  void initState() {
    super.initState();
    _checkHighscore();
    _saveHistoryIfStandalone();
    _awardXp();
  }

  Future<void> _saveHistoryIfStandalone() async {
  if (widget.session != null) return;
  try {
    await WorkoutHistoryService.add(WorkoutHistoryEntry(
      date: DateTime.now(),
      results: {widget.config.exercise: widget.completedSets},
      targetReps: {widget.config.exercise: widget.config.targetReps},
    ));
  } catch (e, st) {
    debugPrint('FEHLER beim Speichern der Historie: $e\n$st');
  }
}

  Future<void> _awardXp() async {
  final totalReps = widget.completedSets
      .fold<int>(0, (sum, s) => sum + s.leftReps + s.rightReps);
  final xp = 10 + (totalReps ~/ 2);

  try {
    final result = await XpService.addXp(xp);
    widget.session?.earnedXp[widget.config.exercise] = xp;

    if (mounted) {
      setState(() {
        _earnedXp = xp;
        _xpAwarded = true;
      });
    }
    if (result.leveledUp) {
      LevelUpNotifier.trigger(result.newLevel);
    }
  } catch (e, st) {
    debugPrint('FEHLER beim Speichern der XP: $e\n$st');
  }
}

  Future<void> _checkHighscore() async {
  final totalReps = widget.completedSets
      .fold<int>(0, (sum, s) => sum + s.leftReps + s.rightReps);

  try {
    final isRecord = await HighscoreService.checkAndUpdate(
      widget.config.exercise,
      widget.config.sets,
      widget.config.weightKg,
      totalReps,
      widget.totalElapsed,
    );

    if (mounted) {
      setState(() {
        _isNewRecord = isRecord;
        _checkedHighscore = true;
      });
    }
  } catch (e, st) {
    debugPrint('FEHLER beim Speichern des Highscores: $e\n$st');
    if (mounted) setState(() => _checkedHighscore = true);
  }
}

  void _backToExerciseSelect() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final totalLeft =
        widget.completedSets.fold<int>(0, (sum, s) => sum + s.leftReps);
    final totalRight =
        widget.completedSets.fold<int>(0, (sum, s) => sum + s.rightReps);
    final totalReps = totalLeft + totalRight;
    final isDual = trackingConfigs[widget.config.exercise]!.mode ==
        TrackingMode.dualIndependent;

    final advice = calculateWeightAdvice(
      currentWeight: widget.config.weightKg,
      targetReps: widget.config.targetReps,
      sets: widget.completedSets,
    );

    final scaffold = Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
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
                      const Text(
                        'Übung abgeschlossen',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.config.exercise.label,
                        textAlign: TextAlign.center,
                        style:
                            const TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                      if (_xpAwarded) ...[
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.bolt,
                                  color: Colors.cyanAccent, size: 18),
                              const SizedBox(width: 6),
                              Text('+$_earnedXp XP für diese Übung',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                      if (_checkedHighscore && _isNewRecord) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.amber.shade700,
                                Colors.amber.shade400
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber.withValues(alpha: 0.4),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.military_tech, color: Colors.white),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Neuer Rekord für diese Kombination!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      isDual
                          ? Row(
                              children: [
                                Expanded(
                                    child: _StatBox(
                                        label: 'LINKS', value: '$totalLeft')),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: _StatBox(
                                        label: 'RECHTS', value: '$totalRight')),
                              ],
                            )
                          : _StatBox(label: 'REPS GESAMT', value: '$totalReps'),
                      const SizedBox(height: 12),
                      _StatBox(
                        label: 'GESAMTDAUER',
                        value: _format(widget.totalElapsed),
                      ),
                      if (advice != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF17171F),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: (advice.isIncrease
                                      ? Colors.green
                                      : Colors.orange)
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                advice.isIncrease
                                    ? Icons.trending_up
                                    : Icons.trending_down,
                                color: advice.isIncrease
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  advice.message,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      for (var i = 0; i < widget.completedSets.length; i++) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF17171F),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Satz ${i + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                isDual
                                    ? 'L ${widget.completedSets[i].leftReps} · R ${widget.completedSets[i].rightReps}'
                                    : '${widget.completedSets[i].leftReps} Reps',
                                style: const TextStyle(color: Colors.white54),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _format(widget.completedSets[i].duration),
                                style: const TextStyle(
                                  color: Colors.cyanAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < widget.completedSets.length - 1)
                          const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.session != null) ...[
                Builder(builder: (context) {
                  final isLastInPlan = widget.session!.results.keys.length ==
                      widget.session!.exercises.length;
                  return SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => isLastInPlan
                                ? PlanSummaryScreen.live(session: widget.session!)
                                : PlanProgressScreen(session: widget.session!),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8E2DE2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isLastInPlan ? 'Training beenden' : 'Weiter zum Trainingsplan',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  );
                }),
              ] else
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _backToExerciseSelect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8E2DE2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.session == null) return scaffold;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final allDone = widget.session!.exercises
            .every((e) => widget.session!.results.containsKey(e));
        if (allDone) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => PlanSummaryScreen.live(session: widget.session!),
            ),
          );
          return;
        }

        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF17171F),
            title: const Text('Training beenden?',
                style: TextStyle(color: Colors.white)),
            content: const Text(
              'Willst du wirklich das Training beenden?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Beenden',
                    style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => PlanSummaryScreen.live(session: widget.session!),
            ),
          );
        }
      },
      child: scaffold,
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
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
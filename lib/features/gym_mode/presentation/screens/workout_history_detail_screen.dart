import 'package:flutter/material.dart';
import '../../domain/workout_history.dart';
import '../../domain/exercise.dart';
import '../../domain/set_result.dart';
import '../../../../core/l10n.dart';

enum _ExStatus { done, partial, notDone }

class WorkoutHistoryDetailScreen extends StatelessWidget {
  final WorkoutHistoryEntry entry;
  final String displayName;

  const WorkoutHistoryDetailScreen({
    super.key,
    required this.entry,
    required this.displayName,
  });

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  _ExStatus _statusFor(Exercise exercise) {
    final sets = entry.results[exercise];
    if (sets == null || sets.isEmpty) return _ExStatus.notDone;
    final target = entry.targetReps[exercise] ?? 0;
    final allReached =
        sets.every((s) => s.leftReps >= target && s.rightReps >= target);
    return allReached ? _ExStatus.done : _ExStatus.partial;
  }

  @override
  Widget build(BuildContext context) {
    final exercises = entry.results.keys.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(displayName),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatBox(label: t('REPS GESAMT', 'TOTAL REPS'), value: '${entry.totalReps}'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatBox(label: t('DAUER', 'DURATION'), value: _format(entry.totalDuration)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: exercises.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final exercise = exercises[i];
                    final sets = entry.results[exercise]!;
                    final reps =
                        sets.fold<int>(0, (s, r) => s + r.leftReps + r.rightReps);
                    final status = _statusFor(exercise);
                    final color = switch (status) {
                      _ExStatus.done => Colors.green,
                      _ExStatus.partial => Colors.orange,
                      _ExStatus.notDone => Colors.redAccent,
                    };
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF17171F),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            status == _ExStatus.done
                                ? Icons.check_circle
                                : status == _ExStatus.partial
                                    ? Icons.error
                                    : Icons.cancel,
                            color: color,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(exercise.label,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 2),
                                Text(t('${sets.length} Sätze · ${formatAmount(exercise, reps)}', '${sets.length} sets · ${formatAmount(exercise, reps)}'),
                                    style: const TextStyle(
                                        color: Colors.white54, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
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
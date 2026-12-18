import 'package:flutter/material.dart';
import '../../domain/workout_session.dart';
import '../../domain/exercise.dart';
import 'set_config_screen.dart';
import 'plan_summary_screen.dart';
import '../../../../core/l10n.dart';

class PlanProgressScreen extends StatelessWidget {
  final WorkoutSession session;

  const PlanProgressScreen({super.key, required this.session});

  Future<void> _confirmFinish(BuildContext context) async {
  final missing = session.exercises
      .where((e) => !session.results.containsKey(e))
      .toList();

  if (missing.isEmpty) {
    // NEU: alles geschafft -> direkt weiter, keine Rückfrage nötig
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PlanSummaryScreen.live(session: session),
      ),
    );
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF17171F),
      title: Text(t('Training wirklich beenden?', 'Really end the workout?'),
          style: TextStyle(color: Colors.white)),
      content: Text(
        t('Noch offen: ${missing.map((e) => e.label).join(", ")}', 'Still open: ${missing.map((e) => e.label).join(", ")}'),
        style: const TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(t('Abbrechen', 'Cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(t('Beenden', 'End'),
              style: TextStyle(color: Colors.redAccent)),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PlanSummaryScreen.live(session: session),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final nothingDoneYet = session.results.isEmpty;

    return PopScope(
      canPop: nothingDoneYet,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmFinish(context);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D12),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false, // NEU: nie ein Pfeil hier
          toolbarHeight: 72,
          title: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              session.planName ?? t('Trainingsplan', 'Workout plan'),
              overflow: TextOverflow.visible,
              softWrap: true,
              maxLines: 2,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('Wähle die nächste Übung', 'Choose the next exercise'),
                  style: TextStyle(color: Colors.white38, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.separated(
                    itemCount: session.exercises.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final exercise = session.exercises[i];
                      final done = session.results.containsKey(exercise);
                      return _ExerciseRow(
                        exercise: exercise,
                        done: done,
                        onTap: done
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SetConfigScreen(
                                      exercise: exercise,
                                      session: session,
                                    ),
                                  ),
                                );
                              },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (nothingDoneYet)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        t('Zurück', 'Back'),
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _confirmFinish(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8E2DE2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        t('Training beenden', 'End workout'),
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  final Exercise exercise;
  final bool done;
  final VoidCallback? onTap;

  const _ExerciseRow({required this.exercise, required this.done, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF17171F),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? Colors.green : Colors.white38,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  exercise.label,
                  style: TextStyle(
                    color: done ? Colors.white38 : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              if (!done)
                const Icon(Icons.chevron_right,
                    color: Colors.white24, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
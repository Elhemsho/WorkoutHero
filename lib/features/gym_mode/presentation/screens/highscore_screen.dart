import 'package:flutter/material.dart';
import '../../domain/exercise.dart';
import '../../domain/exercise_tracking_config.dart';
import '../../domain/highscore.dart';

class HighscoreScreen extends StatelessWidget {
  final Exercise exercise;

  const HighscoreScreen({super.key, required this.exercise});

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  String _formatWeight(double w) =>
      w == w.roundToDouble() ? w.toStringAsFixed(0) : w.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final isDual =
        trackingConfigs[exercise]?.mode == TrackingMode.dualIndependent;
    final isBodyweight = exercise.equipmentType == EquipmentType.bodyweight;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('${exercise.label} · Highscores'),
      ),
      body: FutureBuilder<List<HighscoreEntry>>(
        future: HighscoreService.getAllForExercise(exercise),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Highscores konnten nicht geladen werden.',
                  style: TextStyle(color: Colors.white54)),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data!;
          if (entries.isEmpty) {
            return const Center(
              child: Text(
                'Noch keine Highscores.\nSchließ eine Übung ab, um zu starten.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54),
              ),
            );
          }

          final allTimeBest = entries
              .map((e) => e.bestSetReps)
              .reduce((a, b) => a > b ? a : b);
          final allTimeTotal =
              entries.fold<int>(0, (sum, e) => sum + e.totalReps);
          final heaviest = entries.first.weight;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Übersicht
              Row(
                children: [
                  Expanded(
                    child: _SummaryTile(
                      label: isDual ? 'BESTER SATZ / ARM' : 'BESTER SATZ',
                      value: '$allTimeBest',
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryTile(
                      label: 'REPS GESAMT',
                      value: '$allTimeTotal',
                      color: Colors.cyanAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryTile(
                      label: isBodyweight ? 'MAX ZUSATZ' : 'MAX GEWICHT',
                      value: '${_formatWeight(heaviest)} kg',
                      color: const Color(0xFF8E2DE2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('PRO GEWICHT',
                  style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              for (final e in entries) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF17171F),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: e.bestSetReps == allTimeBest
                          ? Colors.amber.withValues(alpha: 0.5)
                          : Colors.white12,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8E2DE2).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _formatWeight(e.weight),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            ),
                            const Text('kg',
                                style: TextStyle(
                                    color: Colors.white54, fontSize: 10)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.emoji_events,
                                    color: Colors.amber, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  '${e.bestSetReps} Reps${isDual ? ' pro Arm' : ''}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15),
                                ),
                                const SizedBox(width: 6),
                                const Text('bester Satz',
                                    style: TextStyle(
                                        color: Colors.white38, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${e.totalReps} Reps insgesamt'
                              '${e.bestSetAt != null ? ' · Rekord am ${_formatDate(e.bestSetAt!)}' : ''}',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryTile(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white38, fontSize: 9, letterSpacing: 0.8)),
        ],
      ),
    );
  }
}

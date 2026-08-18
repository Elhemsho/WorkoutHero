import 'package:flutter/material.dart';
import '../../domain/workout_plan.dart';
import 'plan_progress_screen.dart';
import '../../domain/workout_session.dart';
import '../../domain/workout_history.dart';
import '../../domain/xp_service.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  List<WorkoutPlan> _favoritePlans = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<WorkoutHistoryEntry> _weekEntries = [];
int _streak = 0;
int _totalXp = 0;

DateTime _mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

Future<void> _load() async {
  final plans = await WorkoutPlanService.getAll();
  final history = await WorkoutHistoryService.getAll();
  final planHistory = history.where((e) => e.planId != null).toList();

  final monday = _mondayOf(DateTime.now());
  final sunday = monday.add(const Duration(days: 7));
  final weekEntries = planHistory
      .where((e) => !e.date.isBefore(monday) && e.date.isBefore(sunday))
      .toList();

  var week = weekEntries.isNotEmpty
      ? monday
      : monday.subtract(const Duration(days: 7));
  var streak = 0;
  while (true) {
    final weekEnd = week.add(const Duration(days: 7));
    final has = planHistory
        .any((e) => !e.date.isBefore(week) && e.date.isBefore(weekEnd));
    if (!has) break;
    streak++;
    week = week.subtract(const Duration(days: 7));
    if (streak > 104) break;
  }

  final xp = await XpService.getTotalXp();

  if (mounted) {
    setState(() {
      _favoritePlans = plans.where((p) => p.isFavorite).toList();
      _weekEntries = weekEntries;
      _streak = streak;
      _totalXp = xp;
      _loaded = true;
    });
  }
}

  void _startPlan(WorkoutPlan plan) {
  final available = plan.exercises.where((e) => e.isAvailable).toList();
  if (available.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Noch keine spielbare Übung in diesem Plan. Bicep Curls, Push-ups oder Squats hinzufügen, um zu starten.'),
      ),
    );
    return;
  }
  final session = WorkoutSession(
    exercises: available,
    planId: plan.id,
    planName: plan.name,
  );
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PlanProgressScreen(session: session),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.cyanAccent, Color(0xFF8E2DE2)],
                ).createShader(bounds),
                child: const Text(
                  'WORKOUT HERO',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 4),
const Text(
  'Bereit für dein Training?',
  style: TextStyle(color: Colors.white54, fontSize: 13),
),
              const SizedBox(height: 24),
              if (_loaded) ...[
  Row(
    children: [
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF17171F),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.cyanAccent, size: 20),
                  Text(' ${XpService.levelInfoFor(_totalXp).level}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              const Text('Level',
                  style: TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF17171F),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_fire_department,
                      color: Colors.orange, size: 20),
                  Text(' $_streak',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              const Text('Wochen-Streak',
                  style: TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ),
      ),
      
      
    ],
  ),
  
  const SizedBox(height: 24),
],
              const Text(
                'FAVORITEN',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              if (!_loaded)
                const Center(child: CircularProgressIndicator())
              else if (_favoritePlans.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF17171F),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Text(
                    'Noch kein Trainingsplan favorisiert. Wisch nach links zu deinen Plänen und markier einen mit dem Stern.',
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                )
              else
                for (final plan in _favoritePlans) ...[
                  Material(
                    color: const Color(0xFF17171F),
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _startPlan(plan),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: const Color(0xFF8E2DE2)
                                  .withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 26),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plan.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${plan.exercises.length} Übungen',
                                    style: const TextStyle(
                                        color: Colors.white54, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right,
    color: Colors.white38, size: 26),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../domain/workout_plan.dart';
import '../../domain/exercise.dart';
import 'workout_plan_edit_screen.dart';
import 'set_config_screen.dart';
import '../../domain/workout_session.dart';
import 'plan_progress_screen.dart';

class WorkoutPlansScreen extends StatefulWidget {
  const WorkoutPlansScreen({super.key});

  @override
  State<WorkoutPlansScreen> createState() => _WorkoutPlansScreenState();
}

class _WorkoutPlansScreenState extends State<WorkoutPlansScreen> {
  List<WorkoutPlan> _plans = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plans = await WorkoutPlanService.getAll();
    plans.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      return a.name.compareTo(b.name);
    });
    if (mounted) {
      setState(() {
        _plans = plans;
        _loaded = true;
      });
    }
  }

  Future<void> _createPlan() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17171F),
        title: const Text('Neuer Trainingsplan',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Name des Plans'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Erstellen'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      final plan = await WorkoutPlanService.createPlan(name);
      await _load();
      if (mounted) {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => WorkoutPlanEditScreen(planId: plan.id),
              ),
            )
            .then((_) => _load());
      }
    }
  }

  Future<void> _toggleFavorite(WorkoutPlan plan) async {
    plan.isFavorite = !plan.isFavorite;
    await WorkoutPlanService.updatePlan(plan);
    _load();
  }

  void _startPlan(WorkoutPlan plan) {
  if (plan.exercises.length < 3) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ein Trainingsplan braucht mindestens 3 Übungen. Tipp auf den Stift, um Übungen hinzuzufügen.'),
      ),
    );
    return;
  }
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
      builder: (_) => PlanProgressScreen(session: session), // war SetConfigScreen
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Trainingspläne'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _createPlan,
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _plans.isEmpty
              ? const Center(
                  child: Text(
                    'Noch keine Trainingspläne.\nErstell einen mit dem + oben.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54),
                  ),
                )
              : SafeArea(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _plans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final plan = _plans[index];
                      return Material(
                        color: const Color(0xFF17171F),
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _startPlan(plan),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 82),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              children: [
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
                                      const SizedBox(height: 4),
                                      Text(
                                        plan.exercises.length < 3
                                            ? '${plan.exercises.length} Übungen · mind. 3 nötig'
                                            : '${plan.exercises.length} Übungen',
                                        style: TextStyle(
                                            color: plan.exercises.length < 3
                                                ? Colors.orangeAccent
                                                : Colors.white54,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        border: Border.all(
                                            color: Colors.white12),
                                      ),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: Icon(
                                          plan.isFavorite
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: plan.isFavorite
                                              ? Colors.amber
                                              : Colors.white38,
                                          size: 18,
                                        ),
                                        onPressed: () =>
                                            _toggleFavorite(plan),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        border: Border.all(
                                            color: Colors.white12),
                                      ),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.edit,
                                            color: Colors.white70, size: 18),
                                        onPressed: () {
                                          Navigator.of(context)
                                              .push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      WorkoutPlanEditScreen(
                                                          planId: plan.id),
                                                ),
                                              )
                                              .then((_) => _load());
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.chevron_right,
                                    color: Colors.white24, size: 22),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
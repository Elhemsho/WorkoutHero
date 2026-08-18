import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/exercise.dart';
import '../../domain/workout_config.dart';
import '../../../pose_tracking/presentation/screens/camera_preview_screen.dart';
import '../../domain/exercise_info.dart';
import '../../domain/recent_exercises.dart';
import '../../domain/workout_session.dart';
import '../../../../core/user_scope.dart';

double _weightStep(double current) {
  if (current % 5 == 0) return 2.5;
  if (current % 2 == 0) return 2;
  return 2.5;
}

class SetConfigScreen extends StatefulWidget {
  final Exercise exercise;
  final WorkoutSession? session;

  const SetConfigScreen({super.key, required this.exercise, this.session});

  @override
  State<SetConfigScreen> createState() => _SetConfigScreenState();
}

class _SetConfigScreenState extends State<SetConfigScreen> {
  int _sets = 3;
  double _weight = 10;
  int _targetReps = 12;
  int _restSeconds = 120;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadLastConfig();
  }

  Future<void> _loadLastConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = UserScope.key(widget.exercise.name);
    setState(() {
      _sets = prefs.getInt('${prefix}_sets') ?? 3;
      final isBodyweight =
          widget.exercise.equipmentType == EquipmentType.bodyweight;
      _weight = prefs.getDouble('${prefix}_weight') ?? (isBodyweight ? 0 : 10);
      _targetReps = prefs.getInt('${prefix}_targetReps') ?? 12;
      _restSeconds = prefs.getInt('${prefix}_restSeconds') ?? 120;
      _loaded = true;
    });
  }

  Future<void> _saveConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = UserScope.key(widget.exercise.name);
    await prefs.setInt('${prefix}_sets', _sets);
    await prefs.setDouble('${prefix}_weight', _weight);
    await prefs.setInt('${prefix}_targetReps', _targetReps);
    await prefs.setInt('${prefix}_restSeconds', _restSeconds);
  }

  Future<void> _editWeightManually() async {
    final controller =
        TextEditingController(text: _weight.toStringAsFixed(1));
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17171F),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        title: const Text('Gewicht eingeben',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            suffixText: 'kg',
            suffixStyle: TextStyle(color: Colors.white54),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () {
              final parsed = double.tryParse(
                  controller.text.replaceAll(',', '.'));
              Navigator.pop(ctx, parsed);
            },
            child: const Text('Übernehmen'),
          ),
        ],
      ),
    );

    if (result != null && result >= 0) {
      setState(() => _weight = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0D12),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(widget.exercise.label),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showInfoDialog(context, widget.exercise),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              if (widget.session == null) ...[
  Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: const Color(0xFF17171F),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white12),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, color: Colors.white38, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Freies Training — zählt nicht in deine Trainingsplan-Statistiken.',
            style: const TextStyle(color: Colors.white38, fontSize: 11.5),
          ),
        ),
      ],
    ),
  ),
],
              _Stepper(
                label: 'SÄTZE',
                value: '$_sets',
                onMinus: () =>
                    setState(() => _sets = (_sets - 1).clamp(1, 10)),
                onPlus: () =>
                    setState(() => _sets = (_sets + 1).clamp(1, 10)),
              ),
              const SizedBox(height: 16),
              _Stepper(
                label: widget.exercise.equipmentType == EquipmentType.bodyweight
                    ? 'ZUSATZGEWICHT (kg)'
                    : 'GEWICHT (kg)',
                value: _weight.toStringAsFixed(1),
                onMinus: () => setState(
                    () => _weight = (_weight - _weightStep(_weight)).clamp(0, 300)),
                onPlus: () => setState(
                    () => _weight = (_weight + _weightStep(_weight)).clamp(0, 300)),
                onValueTap: _editWeightManually,
              ),
              const SizedBox(height: 16),
              _Stepper(
                label: 'ZIEL-WIEDERHOLUNGEN',
                value: '$_targetReps',
                onMinus: () => setState(
                    () => _targetReps = (_targetReps - 1).clamp(1, 50)),
                onPlus: () => setState(
                    () => _targetReps = (_targetReps + 1).clamp(1, 50)),
              ),
              if (_sets > 1) ...[
                const SizedBox(height: 16),
                _Stepper(
                  label: 'PAUSE (Sek.)',
                  value: '$_restSeconds',
                  onMinus: () => setState(
                      () => _restSeconds = (_restSeconds - 15).clamp(15, 300)),
                  onPlus: () => setState(
                      () => _restSeconds = (_restSeconds + 15).clamp(15, 300)),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () async {
                    await _saveConfig();
                    await RecentExercisesService.recordUsage(widget.exercise);
                    widget.session?.targetReps[widget.exercise] = _targetReps;
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CameraPreviewScreen(
                          config: WorkoutConfig(
                            exercise: widget.exercise,
                            sets: _sets,
                            weightKg: _weight,
                            targetReps: _targetReps,
                            restSeconds: _restSeconds,
                          ),
                          session: widget.session,
                        ),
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
                  child: const Text(
                    'Weiter',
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
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback? onValueTap;

  const _Stepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.onValueTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ),
          _RoundButton(icon: Icons.remove, onTap: onMinus),
          GestureDetector(
            onTap: onValueTap,
            child: SizedBox(
              width: 56,
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  decoration:
                      onValueTap != null ? TextDecoration.underline : null,
                  decorationColor: Colors.white24,
                ),
              ),
            ),
          ),
          _RoundButton(icon: Icons.add, onTap: onPlus),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white10,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}

void _showInfoDialog(BuildContext context, Exercise exercise) {
  final info = infoFor(exercise);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF17171F),
      title: Text(exercise.label,
          style: const TextStyle(color: Colors.white, fontSize: 18)),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(Icons.accessibility_new,
                    color: Colors.white38, size: 56),
              ),
            ),
            const SizedBox(height: 16),
            const Text('AUSFÜHRUNG',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(info.howTo, style: const TextStyle(color: Colors.white70)),
            if (info.equipmentNote != null) ...[
              const SizedBox(height: 14),
              const Text('EQUIPMENT',
                  style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(info.equipmentNote!,
                  style: const TextStyle(color: Colors.white70)),
            ],
            const SizedBox(height: 14),
            const Text('POSITIONIERUNG',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(info.positioningTip,
                style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Schließen'),
        ),
      ],
    ),
  );
}
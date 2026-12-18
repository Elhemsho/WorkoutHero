import 'package:flutter/material.dart';
import 'exercise_select_screen.dart';
import 'workout_plans_screen.dart';
import '../../../../core/l10n.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0D12), Color(0xFF17171F)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.cyanAccent, Color(0xFF8E2DE2)],
                  ).createShader(bounds),
                  child: const Text(
                    'Workout Hero',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                Text(
                  t('The Rep Simulator', 'The Rep Simulator'),
                  style: TextStyle(
                    fontSize: 20,
                    letterSpacing: 8,
                    color: Colors.white54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(flex: 3),
                _MenuButton(
                  icon: Icons.fitness_center,
                  label: t('Training starten', 'Start workout'),
                  primary: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ExerciseSelectScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _MenuButton(
                  icon: Icons.list_alt,
                  label: t('Workouts', 'Workouts'),
                  primary: false,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const WorkoutPlansScreen()),
                    );
                  },
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              primary ? const Color(0xFF8E2DE2) : const Color(0xFF17171F),
          foregroundColor: Colors.white,
          side: primary
              ? BorderSide.none
              : const BorderSide(color: Colors.white24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: primary ? 6 : 0,
        ),
      ),
    );
  }
}
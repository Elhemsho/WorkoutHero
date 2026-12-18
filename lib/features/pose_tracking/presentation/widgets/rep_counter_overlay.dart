import 'package:flutter/material.dart';
import '../../../../core/l10n.dart';

class RepCounterOverlay extends StatelessWidget {
  final int reps;
  final String stage;
  final String label;

  const RepCounterOverlay({
    super.key,
    required this.reps,
    required this.stage,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = stage == 'up';
    final accent = isUp ? Colors.cyanAccent : const Color(0xFF8E2DE2);

    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.25),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.5,
              color: Colors.white38,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Text(
              '$reps',
              key: ValueKey(reps),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t('REPS', 'REPS'),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 2,
              color: Colors.white54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              isUp ? 'UP' : 'DOWN',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

/// Belohnungen pro Level: alle 5 Level ein neuer Avatar-Rahmen.
class RewardService {
  static const _frames = {
    5: 'Pulsar',
    10: 'Orbit',
    15: 'Inferno',
    20: 'Goldkrone',
    25: 'Prisma',
  };

  static int nextMilestone(int level) => (level ~/ 5 + 1) * 5;

  static List<({IconData icon, String text, bool highlight})> rewardsForLevelUp(
      int level) {
    final frame = _frames[level];
    if (frame != null) {
      return [
        (icon: Icons.blur_circular, text: 'Neuer Avatar-Rahmen: $frame', highlight: true),
      ];
    }
    final next = nextMilestone(level);
    return [
      (
        icon: Icons.flag_outlined,
        text: next <= 25
            ? 'Nächster Rahmen bei Level $next'
            : 'Alle Rahmen freigeschaltet!',
        highlight: false,
      ),
    ];
  }
}

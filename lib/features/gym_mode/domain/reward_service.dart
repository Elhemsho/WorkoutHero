import 'package:flutter/material.dart';
import '../../../core/l10n.dart';

/// Belohnungen pro Level: alle 5 Level ein neuer Avatar-Rahmen.
class RewardService {
  static Map<int, String> get _frames => {
    5: 'Pulsar',
    10: 'Orbit',
    15: 'Inferno',
    20: t('Goldkrone', 'Gold Crown'),
    25: t('Prisma', 'Prism'),
  };

  static int nextMilestone(int level) => (level ~/ 5 + 1) * 5;

  static List<({IconData icon, String text, bool highlight})> rewardsForLevelUp(
      int level) {
    final frame = _frames[level];
    if (frame != null) {
      return [
        (icon: Icons.blur_circular, text: t('Neuer Avatar-Rahmen: $frame', 'New avatar frame: $frame'), highlight: true),
      ];
    }
    final next = nextMilestone(level);
    return [
      (
        icon: Icons.flag_outlined,
        text: next <= 25
            ? t('Nächster Rahmen bei Level $next', 'Next frame at level $next')
            : t('Alle Rahmen freigeschaltet!', 'All frames unlocked!'),
        highlight: false,
      ),
    ];
  }
}

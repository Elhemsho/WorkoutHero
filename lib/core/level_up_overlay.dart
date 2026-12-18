import 'package:flutter/material.dart';
import '../features/gym_mode/domain/level_up_notifier.dart';
import '../features/gym_mode/domain/reward_service.dart';
import '../features/gym_mode/domain/badge_watcher.dart';
import '../features/gym_mode/domain/badge_service.dart';
import '../features/gym_mode/domain/workout_history.dart';
import 'l10n.dart';

/// Ein Popup in der Warteschlange: Level-up oder Badge.
class _Popup {
  final int? level;
  final BadgeUnlock? badge;
  _Popup.level(this.level) : badge = null;
  _Popup.badge(this.badge) : level = null;
}

/// Zeigt Level-ups und neue Badges global über jedem Screen an,
/// nacheinander, jeweils per Tippen wegklickbar.
class LevelUpOverlayHost extends StatefulWidget {
  final Widget child;
  const LevelUpOverlayHost({super.key, required this.child});

  @override
  State<LevelUpOverlayHost> createState() => _LevelUpOverlayHostState();
}

class _LevelUpOverlayHostState extends State<LevelUpOverlayHost>
    with SingleTickerProviderStateMixin {
  final List<_Popup> _queue = [];
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 500));

  _Popup? get _current => _queue.isEmpty ? null : _queue.first;

  @override
  void initState() {
    super.initState();
    LevelUpNotifier.newLevel.addListener(_onLevelUp);
    BadgeWatcher.unlocks.addListener(_onBadges);
    WorkoutHistoryService.version.addListener(BadgeWatcher.check);
  }

  void _enqueue(_Popup p) {
    final wasEmpty = _queue.isEmpty;
    setState(() => _queue.add(p));
    if (wasEmpty) _controller.forward(from: 0);
  }

  void _onLevelUp() {
    final level = LevelUpNotifier.newLevel.value;
    if (level == null) return;
    LevelUpNotifier.newLevel.value = null;
    _enqueue(_Popup.level(level));
  }

  void _onBadges() {
    final list = BadgeWatcher.unlocks.value;
    if (list.isEmpty) return;
    BadgeWatcher.unlocks.value = [];
    for (final b in list) {
      _enqueue(_Popup.badge(b));
    }
  }

  void _dismiss() {
    _controller.reverse().then((_) {
      if (!mounted) return;
      setState(() => _queue.removeAt(0));
      if (_queue.isNotEmpty) _controller.forward(from: 0);
    });
  }

  @override
  void dispose() {
    LevelUpNotifier.newLevel.removeListener(_onLevelUp);
    BadgeWatcher.unlocks.removeListener(_onBadges);
    WorkoutHistoryService.version.removeListener(BadgeWatcher.check);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _current;
    return Stack(
      children: [
        widget.child,
        if (p != null)
          Positioned.fill(
            child: GestureDetector(
              onTap: _dismiss,
              child: Material(
                color: Colors.black87,
                child: Center(
                  child: ScaleTransition(
                    scale: CurvedAnimation(
                        parent: _controller, curve: Curves.elasticOut),
                    child: FadeTransition(
                      opacity: _controller,
                      child: p.level != null
                          ? _LevelUpContent(level: p.level!)
                          : _BadgeContent(unlock: p.badge!),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LevelUpContent extends StatelessWidget {
  final int level;
  const _LevelUpContent({required this.level});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.cyanAccent, Color(0xFF8E2DE2)],
          ).createShader(bounds),
          child: const Icon(Icons.emoji_events, color: Colors.white, size: 72),
        ),
        const SizedBox(height: 12),
        const Text('LEVEL UP!',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 2)),
        const SizedBox(height: 6),
        Text('Level $level',
            style: const TextStyle(
                color: Colors.cyanAccent,
                fontSize: 36,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 18),
        for (final reward in RewardService.rewardsForLevelUp(level))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(reward.icon,
                    color: reward.highlight ? Colors.amber : Colors.white38,
                    size: 18),
                const SizedBox(width: 8),
                Text(reward.text,
                    style: TextStyle(
                        color: reward.highlight ? Colors.white : Colors.white54,
                        fontSize: 14,
                        fontWeight: reward.highlight
                            ? FontWeight.w600
                            : FontWeight.normal)),
              ],
            ),
          ),
        const SizedBox(height: 20),
        Text(t('Zum Schließen tippen', 'Tap to close'),
            style: TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }
}

class _BadgeContent extends StatelessWidget {
  final BadgeUnlock unlock;
  const _BadgeContent({required this.unlock});

  @override
  Widget build(BuildContext context) {
    final color = badgeTierColor(unlock.tier);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF17171F),
              border: Border.all(color: color, width: 3),
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: 0.5),
                    blurRadius: 30,
                    spreadRadius: 2),
              ],
            ),
            child: Icon(unlock.def.icon, color: color, size: 52),
          ),
          const SizedBox(height: 18),
          Text(
            unlock.upgraded ? t('BADGE AUFGESTUFT!', 'BADGE UPGRADED!') : t('BADGE FREIGESCHALTET!', 'BADGE UNLOCKED!'),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          Text(unlock.def.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(tierLabel(unlock.tier),
              style: TextStyle(
                  color: color, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(unlock.def.description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 20),
          Text(t('Zum Schließen tippen', 'Tap to close'),
              style: TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }
}

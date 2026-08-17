import 'package:flutter/material.dart';
import '../features/gym_mode/domain/level_up_notifier.dart';

class LevelUpOverlayHost extends StatefulWidget {
  final Widget child;
  const LevelUpOverlayHost({super.key, required this.child});

  @override
  State<LevelUpOverlayHost> createState() => _LevelUpOverlayHostState();
}

class _LevelUpOverlayHostState extends State<LevelUpOverlayHost>
    with SingleTickerProviderStateMixin {
  int? _level;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    LevelUpNotifier.newLevel.addListener(_onLevelUp);
  }

  void _onLevelUp() {
    final level = LevelUpNotifier.newLevel.value;
    if (level == null) return;
    setState(() => _level = level);
    _controller.forward(from: 0);
    LevelUpNotifier.newLevel.value = null;
  }

  void _dismiss() {
    _controller.reverse().then((_) {
      if (mounted) setState(() => _level = null);
    });
  }

  @override
  void dispose() {
    LevelUpNotifier.newLevel.removeListener(_onLevelUp);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_level != null)
          Positioned.fill(
            child: GestureDetector(
              onTap: _dismiss,
              child: Container(
                color: Colors.black87,
                child: Center(
                  child: ScaleTransition(
                    scale:
                        CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
                    child: FadeTransition(
                      opacity: _controller,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Colors.cyanAccent, Color(0xFF8E2DE2)],
                            ).createShader(bounds),
                            child: const Icon(Icons.emoji_events,
                                color: Colors.white, size: 72),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'LEVEL UP!',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Level $_level',
                            style: const TextStyle(
                                color: Colors.cyanAccent,
                                fontSize: 36,
                                fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF17171F),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: const Text('Belohnungen',
                                style: TextStyle(
                                    color: Colors.white54, fontSize: 13)),
                          ),
                          const SizedBox(height: 20),
                          const Text('Zum Schließen tippen',
                              style:
                                  TextStyle(color: Colors.white38, fontSize: 11)),
                        ],
                      ),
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
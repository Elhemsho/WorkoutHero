import 'dart:math';
import 'package:flutter/material.dart';

class LevelRing extends StatefulWidget {
  final int level;
  final Widget child;
  const LevelRing({super.key, required this.level, required this.child});

  @override
  State<LevelRing> createState() => _LevelRingState();
}

class _LevelRingState extends State<LevelRing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.level < 5) return SizedBox(width: 88, height: 88, child: widget.child);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: _RingPainter(level: widget.level, rotation: _controller.value * 2 * pi),
        child: SizedBox(width: 96, height: 96, child: Center(child: widget.child)),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final int level;
  final double rotation;
  _RingPainter({required this.level, required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    if (level >= 20) {
      // Gold: rotierender Farbverlauf-Ring + kleine Sterne drumherum
      final gradient = SweepGradient(
        colors: const [Colors.amber, Colors.white, Colors.amber, Colors.orange, Colors.amber],
        transform: GradientRotation(rotation),
      );
      final paint = Paint()
        ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      canvas.drawCircle(center, radius, paint);
      for (var i = 0; i < 6; i++) {
        final angle = rotation + i * (2 * pi / 6);
        final pos = center + Offset(cos(angle), sin(angle)) * (radius + 8);
        _drawStar(canvas, pos, 3, Colors.amber);
      }
    } else if (level >= 15) {
      // Silber/Pink: Doppelring, äußerer gestrichelt
      final paint = Paint()
        ..color = Colors.pinkAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(center, radius, paint);
      _drawDashedCircle(canvas, center, radius + 6, Colors.pinkAccent.withValues(alpha: 0.6));
    } else if (level >= 10) {
      // Cyan: Doppelring solide
      final outer = Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      final inner = Paint()
        ..color = Colors.cyanAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(center, radius + 5, outer);
      canvas.drawCircle(center, radius, inner);
    } else {
      // Lila: gestrichelter Einzelring
      _drawDashedCircle(canvas, center, radius, const Color(0xFF8E2DE2));
    }
  }

  void _drawDashedCircle(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    const dashCount = 24;
    for (var i = 0; i < dashCount; i++) {
      if (i.isOdd) continue;
      final start = i * (2 * pi / dashCount);
      final end = start + (2 * pi / dashCount) * 0.6;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, end - start, false, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double size, Color color) {
    final paint = Paint()..color = color;
    canvas.drawCircle(center, size, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.level != level || oldDelegate.rotation != rotation;
}
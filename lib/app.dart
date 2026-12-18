import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/level_up_overlay.dart';
import 'core/auth_gate.dart';

class AeternaApp extends StatefulWidget {
  const AeternaApp({super.key});

  @override
  State<AeternaApp> createState() => _AeternaAppState();
}

class _AeternaAppState extends State<AeternaApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkoutHero',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AuthGate(),
      builder: (context, child) =>
          LevelUpOverlayHost(child: child ?? const SizedBox()),
    );
  }
}

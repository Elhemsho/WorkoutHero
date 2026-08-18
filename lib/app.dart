import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/gym_mode/presentation/screens/home_screen.dart';
import 'app_shell.dart';
import 'core/level_up_overlay.dart'; // Import oben ergänzen
import 'core/auth_gate.dart';

class AeternaApp extends StatelessWidget {
  const AeternaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkoutHero',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AuthGate(),
      builder: (context, child) => LevelUpOverlayHost(child: child ?? const SizedBox()),
    );
  }
}

class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Aeterna: The Gauntlet'),
      ),
    );
  }
}
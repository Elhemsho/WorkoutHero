import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/gym_mode/presentation/screens/home_screen.dart';
import 'app_shell.dart';

class AeternaApp extends StatelessWidget {
  const AeternaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkoutHero',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AppShell(),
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
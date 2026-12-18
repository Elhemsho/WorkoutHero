import 'package:flutter/material.dart';
import 'features/gym_mode/presentation/screens/quests_screen.dart';
import 'features/gym_mode/presentation/screens/workout_plans_screen.dart';
import 'features/gym_mode/presentation/screens/main_dashboard_screen.dart';
import 'features/gym_mode/presentation/screens/exercise_select_screen.dart';
import 'features/gym_mode/presentation/screens/profile_screen.dart';
import 'core/l10n.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _pageController = PageController(initialPage: 2);
  int _currentIndex = 2;

  final _pages = const [
    QuestsScreen(),
    WorkoutPlansScreen(),
    MainDashboardScreen(),
    ExerciseSelectScreen(),
    ProfileScreen(),
  ];

  void _onNavTap(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
  currentIndex: _currentIndex,
  onTap: _onNavTap,
  type: BottomNavigationBarType.fixed,
  backgroundColor: const Color(0xFF17171F),
  selectedItemColor: const Color(0xFF8E2DE2),
  unselectedItemColor: Colors.white38,
  selectedFontSize: 12, // NEU
  unselectedFontSize: 12, // NEU
  items: [
          BottomNavigationBarItem(
              icon: Icon(Icons.emoji_events_outlined), label: 'Quests'),
          BottomNavigationBarItem(
              icon: Icon(Icons.list_alt), label: t('Pläne', 'Plans')),
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.fitness_center), label: t('Übungen', 'Exercises')),
          BottomNavigationBarItem(
              icon: Icon(Icons.person), label: t('Profil', 'Profile')),
        ],
      ),
    );
  }
}
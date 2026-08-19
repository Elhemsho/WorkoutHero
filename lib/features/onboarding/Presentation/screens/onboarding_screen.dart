import 'package:flutter/material.dart';
import '../../../../core/user_prefs_service.dart';
import '../../../../app_shell.dart';

const _experienceOptions = ['Anfänger', 'Fortgeschritten', 'Profi'];
const _goalOptions = ['Muskelaufbau', 'Abnehmen', 'Allgemeine Fitness', 'Kraft steigern'];

class OnboardingScreen extends StatefulWidget {
  final bool isEditing; // true = aus Einstellungen aufgerufen, kehrt zurück statt zu AppShell

  const OnboardingScreen({super.key, this.isEditing = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _heightController = TextEditingController(text: '175');
  final _weightController = TextEditingController(text: '75');
  String _experience = 'Anfänger';
  String _goal = 'Allgemeine Fitness';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final data = await UserPrefsService.getBodyData();
    if (mounted) {
      setState(() {
        if (data['heightCm'] != null) _heightController.text = (data['heightCm'] as double).toStringAsFixed(0);
        if (data['weightKg'] != null) _weightController.text = (data['weightKg'] as double).toStringAsFixed(0);
        if (data['experience'] != null) _experience = data['experience'] as String;
        if (data['goal'] != null) _goal = data['goal'] as String;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final height = double.tryParse(_heightController.text.replaceAll(',', '.')) ?? 175;
    final weight = double.tryParse(_weightController.text.replaceAll(',', '.')) ?? 75;

    await UserPrefsService.saveBodyData(
      heightCm: height,
      weightKg: weight,
      experience: _experience,
      goal: _goal,
    );
    await UserPrefsService.setOnboarded();

    if (!mounted) return;
    if (widget.isEditing) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AppShell()),
      );
    }
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: widget.isEditing
          ? AppBar(backgroundColor: Colors.transparent, title: const Text('Körperdaten'))
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.isEditing) ...[
                  const SizedBox(height: 12),
                  const Text('Erzähl uns von dir',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text('Damit wir deine Werte besser einordnen können.',
                      style: TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 32),
                ],
                Row(
                  children: [
                    Expanded(child: _NumberField(label: 'Größe (cm)', controller: _heightController)),
                    const SizedBox(width: 12),
                    Expanded(child: _NumberField(label: 'Gewicht (kg)', controller: _weightController)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('ERFAHRUNG', style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _experienceOptions.map((e) => _Chip(
                    label: e,
                    active: _experience == e,
                    onTap: () => setState(() => _experience = e),
                  )).toList(),
                ),
                const SizedBox(height: 24),
                const Text('ZIEL', style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _goalOptions.map((g) => _Chip(
                    label: g,
                    active: _goal == g,
                    onTap: () => setState(() => _goal = g),
                  )).toList(),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8E2DE2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _saving
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(widget.isEditing ? 'Speichern' : 'Los geht\'s', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const _NumberField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF17171F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFF8E2DE2) : const Color(0xFF17171F),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: active ? Colors.transparent : Colors.white12),
          ),
          child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.white70, fontWeight: FontWeight.w600, fontSize: 12.5)),
        ),
      ),
    );
  }
}
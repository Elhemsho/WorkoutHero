import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/user_prefs_service.dart';
import '../../../../core/auth_gate.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  Map<String, dynamic> _bodyData = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sound = await UserPrefsService.getSoundEnabled();
    final body = await UserPrefsService.getBodyData();
    if (mounted) {
      setState(() {
        _soundEnabled = sound;
        _bodyData = body;
        _loaded = true;
      });
    }
  }

  Future<void> _toggleSound(bool value) async {
    await UserPrefsService.setSoundEnabled(value);
    setState(() => _soundEnabled = value);
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17171F),
        title: const Text('Sprache', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Deutsch', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.check, color: Colors.cyanAccent),
              onTap: () => Navigator.pop(ctx),
            ),
            ListTile(
              title: const Text('English', style: TextStyle(color: Colors.white38)),
              subtitle: const Text('Bald verfügbar', style: TextStyle(color: Colors.white24, fontSize: 11)),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Englisch ist noch nicht verfügbar.')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editSingleValue({
    required String title,
    required String suffix,
    required double? currentValue,
    required Future<void> Function(double) onSave,
  }) async {
    final controller = TextEditingController(text: currentValue?.toStringAsFixed(0) ?? '');
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17171F),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(suffixText: suffix, suffixStyle: const TextStyle(color: Colors.white54)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
          TextButton(
            onPressed: () {
              final parsed = double.tryParse(controller.text.replaceAll(',', '.'));
              Navigator.pop(ctx, parsed);
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      await onSave(result);
      _load();
    }
  }

  void _editHeight() => _editSingleValue(
        title: 'Größe',
        suffix: 'cm',
        currentValue: _bodyData['heightCm'] as double?,
        onSave: (v) => UserPrefsService.saveBodyData(
          heightCm: v,
          weightKg: (_bodyData['weightKg'] as double?) ?? 75,
          experience: (_bodyData['experience'] as String?) ?? 'Anfänger',
          goal: (_bodyData['goal'] as String?) ?? 'Allgemeine Fitness',
        ),
      );

  void _editWeight() => _editSingleValue(
        title: 'Gewicht',
        suffix: 'kg',
        currentValue: _bodyData['weightKg'] as double?,
        onSave: (v) => UserPrefsService.saveBodyData(
          heightCm: (_bodyData['heightCm'] as double?) ?? 175,
          weightKg: v,
          experience: (_bodyData['experience'] as String?) ?? 'Anfänger',
          goal: (_bodyData['goal'] as String?) ?? 'Allgemeine Fitness',
        ),
      );

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Einstellungen'),
      ),
      body: SafeArea(
        child: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text('KONTO',
                      style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF17171F),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(label: 'E-Mail', value: user?.email ?? 'Unbekannt'),
                        const Divider(color: Colors.white12, height: 24),
                        _EditableInfoRow(
                          label: 'Größe',
                          value: _bodyData['heightCm'] != null
                              ? '${(_bodyData['heightCm'] as double).toStringAsFixed(0)} cm'
                              : '—',
                          onEdit: _editHeight,
                        ),
                        const SizedBox(height: 10),
                        _EditableInfoRow(
                          label: 'Gewicht',
                          value: _bodyData['weightKg'] != null
                              ? '${(_bodyData['weightKg'] as double).toStringAsFixed(0)} kg'
                              : '—',
                          onEdit: _editWeight,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text('APP',
                      style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF17171F),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.language, color: Colors.white70),
                          title: const Text('Sprache', style: TextStyle(color: Colors.white)),
                          trailing: const Text('Deutsch', style: TextStyle(color: Colors.white38)),
                          onTap: _showLanguageDialog,
                        ),
                        const Divider(color: Colors.white12, height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.volume_up_outlined, color: Colors.white70),
                          title: const Text('Sounds', style: TextStyle(color: Colors.white)),
                          value: _soundEnabled,
                          activeColor: const Color(0xFF8E2DE2),
                          onChanged: _toggleSound,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Supabase.instance.client.auth.signOut();
                        if (context.mounted) {
                          Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const AuthGate()),
                            (route) => false,
                          );
                        }
                      },
                      icon: const Icon(Icons.logout, color: Colors.redAccent),
                      label: const Text('Abmelden', style: TextStyle(color: Colors.redAccent)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}

class _EditableInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onEdit;
  const _EditableInfoRow({required this.label, required this.value, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(width: 8),
        InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(20),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.edit_outlined, color: Colors.white38, size: 16),
          ),
        ),
      ],
    );
  }
}
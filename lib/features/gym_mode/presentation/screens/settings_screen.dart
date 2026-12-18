import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/user_prefs_service.dart';
import '../../../../core/auth_gate.dart';
import '../../../../core/home_widget_service.dart';
import '../../../../core/support_service.dart';
import '../../../../core/notification_service.dart';
import '../../../legal/privacy_policy_screen.dart';
import '../../../onboarding/presentation/screens/intro_tour_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  bool _reminders = true;
  bool _deleting = false;
  Map<String, dynamic> _bodyData = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sound = await UserPrefsService.getSoundEnabled();
    final reminders = await UserPrefsService.getRemindersEnabled();
    final body = await UserPrefsService.getBodyData();
    if (mounted) {
      setState(() {
        _soundEnabled = sound;
        _reminders = reminders;
        _bodyData = body;
        _loaded = true;
      });
    }
  }

  Future<void> _toggleSound(bool value) async {
    await UserPrefsService.setSoundEnabled(value);
    setState(() => _soundEnabled = value);
  }

  Future<void> _toggleReminders(bool value) async {
    if (value) {
      final ok = await NotificationService.requestPermission();
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'Benachrichtigungen sind blockiert. Erlaube sie in den Handy-Einstellungen.')));
        }
        return;
      }
    } else {
      await NotificationService.cancelAll();
    }
    await UserPrefsService.setRemindersEnabled(value);
    setState(() => _reminders = value);
  }

  Future<void> _goToLogin() async {
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount() async {
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFF17171F),
          title: const Text('Konto löschen?',
              style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dein Konto und alle Daten (Pläne, Trainings, XP, Badges, Freunde) werden endgültig gelöscht. '
                  'Das kann nicht rückgängig gemacht werden.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                const Text('Tippe LÖSCHEN zur Bestätigung:',
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
                TextField(
                  controller: ctrl,
                  onChanged: (_) => setD(() {}),
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen')),
            TextButton(
              onPressed: ctrl.text.trim().toUpperCase() == 'LÖSCHEN'
                  ? () => Navigator.pop(ctx, true)
                  : null,
              child: const Text('Endgültig löschen',
                  style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (confirmed != true) return;

    setState(() => _deleting = true);
    try {
      await Supabase.instance.client.rpc('delete_my_account');
      await NotificationService.cancelAll();
      await HomeWidgetService.clear();
      try {
        await Supabase.instance.client.auth.signOut();
      } catch (_) {} // Session ist nach dem Löschen ungültig
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dein Konto wurde gelöscht.')));
      await _goToLogin();
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Löschen fehlgeschlagen. Bitte versuch es später nochmal.')));
    }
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
        onSave: UserPrefsService.setHeight,
      );

  void _editWeight() => _editSingleValue(
        title: 'Gewicht',
        suffix: 'kg',
        currentValue: _bodyData['weightKg'] as double?,
        onSave: UserPrefsService.setWeight,
      );

  Future<void> _editGender() async {
    final current = _bodyData['gender'] as String?;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF17171F),
        title: const Text('Geschlecht', style: TextStyle(color: Colors.white)),
        children: [
          for (final g in genderOptions)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, g),
              child: Row(
                children: [
                  Expanded(child: Text(g, style: const TextStyle(color: Colors.white))),
                  if (g == current) const Icon(Icons.check, color: Colors.cyanAccent, size: 18),
                ],
              ),
            ),
        ],
      ),
    );
    if (result != null) {
      await UserPrefsService.setGender(result);
      _load();
    }
  }

  Future<void> _editWeeklyGoal() async {
    var selected = _bodyData['weeklyGoal'] as int? ?? UserPrefsService.defaultWeeklyGoal;
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF17171F),
          title: const Text('Wochenziel', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Trainings pro Woche', style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => setDialogState(() => selected = (selected - 1).clamp(1, 7)),
                    icon: const Icon(Icons.remove, color: Colors.white),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text('$selected',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    onPressed: () => setDialogState(() => selected = (selected + 1).clamp(1, 7)),
                    icon: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
            TextButton(onPressed: () => Navigator.pop(ctx, selected), child: const Text('Speichern')),
          ],
        ),
      ),
    );
    if (result != null) {
      await UserPrefsService.setWeeklyGoal(result);
      _load();
    }
  }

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
                        const SizedBox(height: 10),
                        _EditableInfoRow(
                          label: 'Geschlecht',
                          value: (_bodyData['gender'] as String?) ?? '—',
                          onEdit: _editGender,
                        ),
                        const SizedBox(height: 10),
                        _EditableInfoRow(
                          label: 'Wochenziel',
                          value: '${_bodyData['weeklyGoal'] ?? UserPrefsService.defaultWeeklyGoal}× pro Woche',
                          onEdit: _editWeeklyGoal,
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
                        const Divider(color: Colors.white12, height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.notifications_none, color: Colors.white70),
                          title: const Text('Erinnerungen', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Wochenziel & Streak', style: TextStyle(color: Colors.white38, fontSize: 12)),
                          value: _reminders,
                          activeColor: const Color(0xFF8E2DE2),
                          onChanged: _toggleReminders,
                        ),
                        const Divider(color: Colors.white12, height: 1),
                        ListTile(
                          leading: const Icon(Icons.school_outlined, color: Colors.white70),
                          title: const Text('App-Einführung', style: TextStyle(color: Colors.white)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.white38),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => const IntroTourScreen(fromSettings: true))),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text('SUPPORT',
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
                          leading: const Icon(Icons.chat_bubble_outline, color: Colors.white70),
                          title: const Text('Feedback senden', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Ideen, Lob oder Kritik', style: TextStyle(color: Colors.white38, fontSize: 12)),
                          onTap: () => SupportService.showMessageDialog(
                            context,
                            type: 'feedback',
                            title: 'Feedback',
                            hint: 'Was können wir besser machen?',
                          ),
                        ),
                        const Divider(color: Colors.white12, height: 1),
                        ListTile(
                          leading: const Icon(Icons.bug_report_outlined, color: Colors.white70),
                          title: const Text('Problem melden', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Etwas funktioniert nicht?', style: TextStyle(color: Colors.white38, fontSize: 12)),
                          onTap: () => SupportService.showMessageDialog(
                            context,
                            type: 'bug',
                            title: 'Problem melden',
                            intro: 'Beschreib kurz, was passiert ist und bei welcher Übung bzw. welchem Bildschirm.',
                            hint: 'z.B. Squats werden nicht gezählt, wenn …',
                          ),
                        ),
                        const Divider(color: Colors.white12, height: 1),
                        ListTile(
                          leading: const Icon(Icons.mail_outline, color: Colors.white70),
                          title: const Text('Kontakt', style: TextStyle(color: Colors.white)),
                          subtitle: const Text(SupportService.supportEmail, style: TextStyle(color: Colors.white38, fontSize: 12)),
                          trailing: const Icon(Icons.copy, color: Colors.white38, size: 18),
                          onTap: () => SupportService.copyEmail(context),
                        ),
                        const Divider(color: Colors.white12, height: 1),
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined, color: Colors.white70),
                          title: const Text('Datenschutz', style: TextStyle(color: Colors.white)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.white38),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => const PrivacyPolicyScreen())),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text('Workout Hero · Version ${SupportService.appVersion}',
                        style: TextStyle(color: Colors.white24, fontSize: 11)),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await HomeWidgetService.clear();
                        await NotificationService.cancelAll();
                        await Supabase.instance.client.auth.signOut();
                        await _goToLogin();
                      },
                      icon: const Icon(Icons.logout, color: Colors.redAccent),
                      label: const Text('Abmelden', style: TextStyle(color: Colors.redAccent)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: _deleting ? null : _deleteAccount,
                      icon: _deleting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.delete_forever_outlined,
                              color: Colors.white38, size: 18),
                      label: const Text('Konto löschen',
                          style: TextStyle(color: Colors.white38)),
                    ),
                  ),
                  const SizedBox(height: 20),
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
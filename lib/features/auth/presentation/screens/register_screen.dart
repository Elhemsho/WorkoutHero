import 'package:flutter/material.dart';
import '../../../../core/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../social/domain/friends_service.dart';
import '../../../legal/privacy_policy_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
  final username = _usernameController.text.trim().toLowerCase();
  if (!FriendsService.usernamePattern.hasMatch(username)) {
    setState(() => _error =
        'Benutzername: 3–20 Zeichen, nur Kleinbuchstaben, Zahlen und _.');
    return;
  }
  if (_passwordController.text != _confirmController.text) {
    setState(() => _error = 'Passwörter stimmen nicht überein.');
    return;
  }
  if (_passwordController.text.length < 6) {
    setState(() => _error = 'Passwort muss mind. 6 Zeichen haben.');
    return;
  }

  setState(() {
    _loading = true;
    _error = null;
  });
  try {
    final available = await SupabaseConfig.client
        .rpc('username_available', params: {'name': username});
    if (available != true) {
      setState(() => _error = 'Der Benutzername @$username ist schon vergeben.');
      return;
    }
    final res = await SupabaseConfig.client.auth.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      data: {'username': username}, // Profil wird in Supabase automatisch angelegt
    );
    // Supabase meldet bei bereits registrierter E-Mail (mit aktiver
    // Bestätigung) keinen Fehler, sondern einen User ohne Identitäten.
    if (res.user != null && (res.user!.identities?.isEmpty ?? false)) {
      setState(() => _error = 'Diese E-Mail wird bereits verwendet. Melde dich stattdessen an.');
      return;
    }
    if (res.session != null) {
      await FriendsService.setUsername(username); // Absicherung
      if (mounted) Navigator.of(context).pop();
    } else {
      // E-Mail-Bestätigung ist aktiv: erst nach Klick auf den Link einloggen
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF17171F),
          title: const Text('Fast geschafft!', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Wir haben dir eine E-Mail geschickt. Bestätige deine Adresse über den Link und melde dich danach an.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    }
  } on AuthException catch (e) {
  final m = e.message.toLowerCase();
  setState(() => _error = m.contains('already registered') || m.contains('already exists')
      ? 'Diese E-Mail wird bereits verwendet. Melde dich stattdessen an.'
      : m.contains('rate limit') || m.contains('too many requests')
          ? 'Zu viele Versuche. Bitte kurz warten.'
          : m.contains('password')
              ? 'Passwort muss mindestens 6 Zeichen haben.'
              : 'Registrierung fehlgeschlagen.');
} catch (e) {
  setState(() => _error = 'Unerwarteter Fehler.');
} finally {
  if (mounted) setState(() => _loading = false);
}
}

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                const Text(
                  'Konto erstellen',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Starte deine Fitness-Reise',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 32),
                _RegField(controller: _usernameController, hint: 'Benutzername', icon: Icons.alternate_email),
                const Padding(
                  padding: EdgeInsets.only(top: 6, left: 4),
                  child: Text('Darüber finden dich Freunde. 3–20 Zeichen: a–z, 0–9, _',
                      style: TextStyle(color: Colors.white38, fontSize: 11.5)),
                ),
                const SizedBox(height: 14),
                _RegField(controller: _emailController, hint: 'E-Mail', icon: Icons.email_outlined),
                const SizedBox(height: 14),
                _RegField(controller: _passwordController, hint: 'Passwort', icon: Icons.lock_outline, obscure: true),
                const SizedBox(height: 14),
                _RegField(controller: _confirmController, hint: 'Passwort bestätigen', icon: Icons.lock_outline, obscure: true),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8E2DE2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _loading
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Registrieren', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
                    child: const Text.rich(
                      TextSpan(
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                        children: [
                          TextSpan(text: 'Mit der Registrierung akzeptierst du unsere '),
                          TextSpan(
                            text: 'Datenschutzerklärung',
                            style: TextStyle(
                                color: Colors.white70,
                                decoration: TextDecoration.underline),
                          ),
                          TextSpan(text: '.'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;

  const _RegField({required this.controller, required this.hint, required this.icon, this.obscure = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}
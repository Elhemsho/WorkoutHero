import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Passwort zurücksetzen per 6-stelligem Code aus der E-Mail.
/// Funktioniert ohne Deep-Link: Code in der App eingeben, neues Passwort setzen.
/// Voraussetzung in Supabase: Mail-Vorlage "Reset Password" enthält {{ .Token }}.
class ForgotPasswordScreen extends StatefulWidget {
  final String? initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final _emailCtrl = TextEditingController(text: widget.initialEmail ?? '');
  final _codeCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _pw2Ctrl = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;
  String? _error;

  SupabaseClient get _c => Supabase.instance.client;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _pwCtrl.dispose();
    _pw2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Bitte eine gültige E-Mail eingeben.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _c.auth.resetPasswordForEmail(email);
      setState(() => _codeSent = true);
    } on AuthException catch (e) {
      final m = e.message.toLowerCase();
      setState(() => _error = m.contains('rate') || m.contains('too many')
          ? 'Zu viele Versuche. Bitte kurz warten.'
          : 'Senden fehlgeschlagen. Bitte später nochmal versuchen.');
    } catch (_) {
      setState(() => _error = 'Unerwarteter Fehler.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final code = _codeCtrl.text.trim();
    if (code.length < 6) {
      setState(() => _error = 'Bitte den Code aus der E-Mail eingeben.');
      return;
    }
    if (_pwCtrl.text.length < 6) {
      setState(() => _error = 'Passwort muss mindestens 6 Zeichen haben.');
      return;
    }
    if (_pwCtrl.text != _pw2Ctrl.text) {
      setState(() => _error = 'Passwörter stimmen nicht überein.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _c.auth.verifyOTP(
        email: _emailCtrl.text.trim(),
        token: code,
        type: OtpType.recovery,
      );
      await _c.auth.updateUser(UserAttributes(password: _pwCtrl.text));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Passwort geändert – du bist jetzt angemeldet.')));
      Navigator.of(context).pop();
    } on AuthException catch (e) {
      final m = e.message.toLowerCase();
      setState(() => _error = m.contains('expired') || m.contains('invalid')
          ? 'Code ungültig oder abgelaufen. Fordere einen neuen an.'
          : 'Zurücksetzen fehlgeschlagen.');
    } catch (_) {
      setState(() => _error = 'Unerwarteter Fehler.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(TextEditingController c, String hint, IconData icon,
      {bool obscure = false, TextInputType? type}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Passwort vergessen',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                _codeSent
                    ? 'Wir haben dir einen 6-stelligen Code geschickt. Gib ihn hier ein und wähle ein neues Passwort.'
                    : 'Gib deine E-Mail ein. Wir schicken dir einen Code zum Zurücksetzen.',
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              ),
              const SizedBox(height: 28),
              _field(_emailCtrl, 'E-Mail', Icons.email_outlined,
                  type: TextInputType.emailAddress),
              if (_codeSent) ...[
                const SizedBox(height: 14),
                _field(_codeCtrl, 'Code aus der E-Mail', Icons.pin_outlined,
                    type: TextInputType.number),
                const SizedBox(height: 14),
                _field(_pwCtrl, 'Neues Passwort', Icons.lock_outline,
                    obscure: true),
                const SizedBox(height: 14),
                _field(_pw2Ctrl, 'Neues Passwort bestätigen', Icons.lock_outline,
                    obscure: true),
              ],
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
              ],
              const SizedBox(height: 28),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed:
                      _loading ? null : (_codeSent ? _resetPassword : _sendCode),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8E2DE2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(_codeSent ? 'Passwort ändern' : 'Code senden',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              if (_codeSent)
                TextButton(
                  onPressed: _loading ? null : _sendCode,
                  child: const Text('Code erneut senden',
                      style: TextStyle(color: Colors.white54)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

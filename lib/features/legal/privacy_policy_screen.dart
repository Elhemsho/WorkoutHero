import 'package:flutter/material.dart';
import '../../core/support_service.dart';

/// Datenschutzerklärung (Stand Dezember 2026).
/// TODO vor Veröffentlichung: Platzhalter [Vorname Nachname] und [Anschrift]
/// ausfüllen und den Text zusätzlich öffentlich ins Netz stellen
/// (der Play Store verlangt eine öffentliche URL).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = <(String, String)>[
    (
      '1. Verantwortlicher',
      '[Vorname Nachname]\n[Anschrift]\nE-Mail: ${SupportService.supportEmail}\n\n'
          'Für alle Fragen zum Datenschutz kannst du dich jederzeit an diese Adresse wenden.'
    ),
    (
      '2. Welche Daten wir verarbeiten',
      '• Konto: E-Mail-Adresse, Passwort (nur verschlüsselt gespeichert), Benutzername.\n'
          '• Körperdaten: Größe, Gewicht, Geschlecht, Trainingserfahrung, Trainingsziel und Wochenziel.\n'
          '• Trainingsdaten: Trainingspläne, absolvierte Übungen, Sätze, Wiederholungen, Gewichte, Dauer, '
          'geschätzter Kalorienverbrauch, Highscores, XP, Level, Quests, Badges und Streak.\n'
          '• Soziale Funktionen: Freundschaftsanfragen und Freundschaften.\n'
          '• Nachrichten: Feedback, Problemmeldungen und Übungsanfragen, die du uns über die App schickst.\n'
          '• App-Einstellungen: z.B. Sound und Erinnerungen.'
    ),
    (
      '3. Kamera',
      'Die App nutzt die Kamera, um deine Bewegungen zu erkennen und Wiederholungen zu zählen. '
          'Die Auswertung passiert ausschließlich auf deinem Gerät (Google ML Kit, On-Device). '
          'Kamerabilder und Videos werden weder gespeichert noch hochgeladen oder an uns oder Dritte übertragen. '
          'Gespeichert wird nur das Ergebnis, also z.B. die Anzahl der Wiederholungen.'
    ),
    (
      '4. Zwecke und Rechtsgrundlagen',
      '• Bereitstellung der App und deines Kontos (Art. 6 Abs. 1 lit. b DSGVO – Vertrag).\n'
          '• Körper- und Trainingsdaten für Statistiken, Kalorienschätzung und Fortschritt. '
          'Soweit es sich dabei um Gesundheitsdaten handelt, verarbeiten wir sie auf Grundlage deiner '
          'ausdrücklichen Einwilligung (Art. 9 Abs. 2 lit. a DSGVO), die du bei der Eingabe gibst. '
          'Du kannst sie jederzeit widerrufen, indem du die Daten änderst oder dein Konto löschst.\n'
          '• Beantwortung deiner Nachrichten (Art. 6 Abs. 1 lit. b und f DSGVO).'
    ),
    (
      '5. Was deine Freunde sehen',
      'Andere Nutzer können dich über deinen Benutzernamen finden und sehen dabei nur Benutzername und Level. '
          'Nur bestätigte Freunde sehen zusätzlich Streak, Anzahl Trainings, Gesamt-Wiederholungen und deine besten Badges. '
          'Körperdaten, Trainingspläne und einzelne Trainings sind für niemanden außer dir sichtbar.'
    ),
    (
      '6. Speicherort und Dienstleister',
      'Deine Daten werden bei Supabase (Supabase Pte. Ltd.) gespeichert, auf Servern in Frankfurt am Main, Deutschland. '
          'Mit Supabase besteht ein Vertrag zur Auftragsverarbeitung. '
          'Die Bewegungserkennung (Google ML Kit) läuft lokal auf deinem Gerät. '
          'Für das Homescreen-Widget werden Streak-Daten lokal auf deinem Gerät gespeichert. '
          'Erinnerungen werden lokal auf deinem Gerät geplant, es wird kein Push-Dienst eines Dritten genutzt. '
          'System-E-Mails (z.B. Code zum Zurücksetzen des Passworts) werden über den Mailserver von Google (Gmail) versendet; '
          'dabei wird deine E-Mail-Adresse an Google übermittelt.'
    ),
    (
      '7. Speicherdauer',
      'Wir speichern deine Daten, solange dein Konto besteht. '
          'Wenn du dein Konto löschst, werden alle Konto-, Körper- und Trainingsdaten sofort und endgültig gelöscht. '
          'Nachrichten an den Support werden dabei anonymisiert.'
    ),
    (
      '8. Deine Rechte',
      'Du hast das Recht auf Auskunft, Berichtigung, Löschung, Einschränkung der Verarbeitung, '
          'Datenübertragbarkeit und Widerspruch sowie das Recht, erteilte Einwilligungen jederzeit zu widerrufen. '
          'Dein Konto und alle Daten kannst du direkt in der App unter Einstellungen → Konto löschen entfernen. '
          'Außerdem kannst du dich bei einer Datenschutz-Aufsichtsbehörde beschweren, '
          'z.B. beim Hessischen Beauftragten für Datenschutz und Informationsfreiheit.'
    ),
    (
      '9. Kinder',
      'Die App richtet sich an Personen ab 16 Jahren.'
    ),
    (
      '10. Änderungen',
      'Wir passen diese Datenschutzerklärung an, wenn sich die App ändert. '
          'Die aktuelle Version findest du immer in der App.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Datenschutz'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const Text('Datenschutzerklärung',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Stand: Dezember 2026',
                style: TextStyle(color: Colors.white38, fontSize: 12)),
            const SizedBox(height: 20),
            for (final (title, body) in _sections) ...[
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
              const SizedBox(height: 6),
              Text(body,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13.5, height: 1.45)),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }
}

import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Einfache Zweisprachigkeit (Deutsch / Englisch).
/// Nutzung: Text(t('Abmelden', 'Log out'))
/// Gespeichert wird lokal auf dem Gerät, damit auch Login/Registrierung
/// schon in der richtigen Sprache erscheinen.
class L10n {
  static const _key = 'app_language';
  static final lang = ValueNotifier<String>('de');

  static bool get isEn => lang.value == 'en';

  /// Beim App-Start aufrufen. Ohne gespeicherte Wahl: Gerätesprache
  /// (Deutsch bei deutschem Gerät, sonst Englisch).
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'de' || saved == 'en') {
      lang.value = saved!;
    } else {
      final device = PlatformDispatcher.instance.locale.languageCode;
      lang.value = device == 'de' ? 'de' : 'en';
    }
  }

  static Future<void> set(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    lang.value = code;
  }

  /// Gespeicherte deutsche Werte (Geschlecht, Erfahrung, Ziel) anzeigen.
  static String value(String? stored) {
    if (stored == null) return '–';
    if (!isEn) return stored;
    return const {
          'Männlich': 'Male',
          'Weiblich': 'Female',
          'Divers': 'Diverse',
          'Anfänger': 'Beginner',
          'Fortgeschritten': 'Intermediate',
          'Profi': 'Pro',
          'Muskelaufbau': 'Build muscle',
          'Abnehmen': 'Lose weight',
          'Allgemeine Fitness': 'General fitness',
          'Kraft steigern': 'Get stronger',
        }[stored] ??
        stored;
  }
}

/// Liefert den Text in der aktuellen Sprache.
String t(String de, String en) => L10n.isEn ? en : de;

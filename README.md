# 💪 Workout Hero – Fitness-App mit Kamera-Wiederholungszählung

> 🚧 In Entwicklung – Veröffentlichung im Google Play Store geplant.

Workout Hero zählt deine Wiederholungen automatisch über die **Handykamera**: Die App erkennt per Pose-Tracking deine Körperhaltung in Echtzeit und zählt jede saubere Wiederholung mit – kein Tippen, kein Mitzählen.

## Features

- 📷 **Automatische Rep-Zählung per Pose-Tracking** – aktuell für Bizeps-Curls (Arme einzeln), Liegestütze und Kniebeugen
- 🗂️ **Übungskatalog** mit Filter nach Muskelgruppe und Übungsart, Infotexte zu jeder Übung
- 📋 **Trainingspläne** erstellen, umbenennen, per Drag & Drop sortieren und favorisieren
- ⏱️ **Geführter Workout-Ablauf**: Countdown → Satz → automatische Pause → nächster Satz
- 🏆 **Highscores** pro Übung, Satzanzahl und Gewicht
- 🏋️ **Gewichts- und Wiederholungsempfehlung** nach jedem Training
- ⭐ **XP, Level-Ups und Abzeichen** als Motivation
- 🔐 **Account mit Cloud-Sync** über Supabase (lokale Daten werden beim ersten Login übernommen)

## Technik

| Bereich | Umsetzung |
|---|---|
| App | Flutter / Dart |
| Pose-Tracking | Google ML Kit Pose Detection, Live-Kamerastream (`camera`) |
| Backend | Supabase (Auth, Cloud-Speicher) |
| Lokal | `shared_preferences` |

### Wie die Rep-Zählung funktioniert

1. ML Kit liefert pro Kamerabild die Positionen der Körperpunkte (Schultern, Ellbogen, Hüfte, Knie …).
2. Daraus werden **Gelenkwinkel** berechnet (`pose_math.dart`), z. B. der Ellbogenwinkel bei Curls.
3. Der `RepCounter` erkennt den Wechsel zwischen „oben“ und „unten“. Gegen Fehlerkennungen muss eine Position über **mehrere Frames stabil** sein, und es gibt eine **Konfidenz-Schwelle pro Übung**.

## Projektstruktur

Feature-First-Aufbau unter `lib/`:

```
lib/
├── core/                  # Theme, Supabase, Auth, Migration
└── features/
    ├── auth/              # Login, Registrierung
    ├── onboarding/
    ├── gym_mode/          # Übungen, Pläne, Sessions, XP, Highscores
    └── pose_tracking/     # Kamera, Pose-Mathe, Rep-Overlay
```

## Lokal starten

```bash
flutter pub get
flutter run
```

Pose-Tracking braucht ein echtes Android-Gerät mit Kamera.

---

© 2026 Henrik Seebach

Alle Rechte vorbehalten – der Code ist nur zur Ansicht veröffentlicht, siehe [LICENSE](LICENSE).
Datenschutzerklärung der App: [docs/index.html](https://henrik-seebach.github.io/WorkoutHero/)

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'user_prefs_service.dart';

/// Lokale Erinnerungen (kein Server, kein Push-Dienst).
/// Wird bei jedem Dashboard-Laden neu geplant, daher immer aktuell.
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const _idGoal = 1;
  static const _idStreak = 2;
  static const _idFuture = [10, 11, 12];

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Erinnerungen',
      channelDescription: 'Erinnerungen an dein Wochenziel und deinen Streak',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
  );

  static Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _initialized = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Fragt (Android 13+) einmalig nach der Berechtigung.
  static Future<bool> requestPermission() async {
    await init();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  static Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  /// [weekCount] Trainings diese Woche, [weeklyGoal] Ziel, [streak] Wochen-Streak
  /// (ohne aktuelle Woche, wenn diese noch leer ist).
  static Future<void> reschedule({
    required int weekCount,
    required int weeklyGoal,
    required int streak,
  }) async {
    try {
      await init();
      await _plugin.cancelAll();
      if (!await UserPrefsService.getRemindersEnabled()) return;

      // Einmal pro Account fragen
      if (!await UserPrefsService.getFlag('notif_permission_asked')) {
        await UserPrefsService.setFlag('notif_permission_asked');
        final ok = await requestPermission();
        if (!ok) {
          await UserPrefsService.setRemindersEnabled(false);
          return;
        }
      }

      final now = DateTime.now();
      final monday = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      final remaining = weeklyGoal - weekCount;

      // Donnerstag 18:00 – Wochenziel noch offen
      final thursday = monday.add(const Duration(days: 3, hours: 18));
      if (remaining > 0 && thursday.isAfter(now)) {
        await _schedule(
          _idGoal,
          thursday,
          'Dein Wochenziel wartet 💪',
          remaining == 1
              ? 'Nur noch 1 Training bis zu deinem Wochenziel!'
              : 'Noch $remaining Trainings bis zu deinem Wochenziel.',
        );
      }

      // Sonntag 17:00 – Streak in Gefahr
      final sunday = monday.add(const Duration(days: 6, hours: 17));
      if (weekCount == 0 && streak > 0 && sunday.isAfter(now)) {
        await _schedule(
          _idStreak,
          sunday,
          'Dein Streak ist in Gefahr 🔥',
          'Trainiere heute noch, sonst verlierst du deinen $streak-Wochen-Streak!',
        );
      }

      // Falls die App länger nicht geöffnet wird: nächste Wochen je Donnerstag
      for (var i = 0; i < _idFuture.length; i++) {
        final date = thursday.add(Duration(days: 7 * (i + 1)));
        await _schedule(
          _idFuture[i],
          date,
          'Zeit fürs Training! 🏋️',
          'Dein Wochenziel: $weeklyGoal× – starte jetzt dein nächstes Training.',
        );
      }
    } catch (e) {
      debugPrint('NotificationService.reschedule: $e');
    }
  }

  static Future<void> _schedule(
      int id, DateTime local, String title, String body) async {
    // Absoluter Zeitpunkt in UTC → keine Zeitzonen-Bibliothek fürs Gerät nötig
    final when = tz.TZDateTime.from(local.toUtc(), tz.UTC);
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}

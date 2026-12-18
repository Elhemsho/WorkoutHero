import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'l10n.dart';

/// Android-Homescreen-Widget (2×1): zeigt den Streak.
/// Flamme farbig, wenn diese Woche schon trainiert wurde, sonst grau.
class HomeWidgetService {
  static const _androidName = 'WorkoutHeroWidgetProvider';

  static Future<void> update({
    required int streak,
    required bool activeThisWeek,
  }) async {
    try {
      await HomeWidget.saveWidgetData<int>('streak', streak);
      await HomeWidget.saveWidgetData<bool>('active_this_week', activeThisWeek);
      await HomeWidget.saveWidgetData<String>('streak_label',
          streak == 1 ? t('Woche', 'week') : t('Wochen', 'weeks'));
      await HomeWidget.updateWidget(androidName: _androidName);
    } catch (e) {
      debugPrint('HomeWidget update fehlgeschlagen: $e');
    }
  }

  /// Beim Abmelden leeren.
  static Future<void> clear() => update(streak: 0, activeThisWeek: false);
}

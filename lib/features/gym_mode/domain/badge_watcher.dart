import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/supabase_kv.dart';
import 'badge_service.dart';
import 'workout_history.dart';

class BadgeUnlock {
  final BadgeDef def;
  final String tier;
  final bool upgraded; // true = höhere Stufe, false = neu freigeschaltet
  BadgeUnlock(this.def, this.tier, this.upgraded);
}

/// Vergleicht nach jedem gespeicherten Training die Badge-Stufen mit dem
/// letzten bekannten Stand und meldet neue/aufgestufte Badges.
class BadgeWatcher {
  static const _key = 'badge_tiers';
  static final ValueNotifier<List<BadgeUnlock>> unlocks = ValueNotifier([]);
  static bool _running = false;

  static Future<void> check() async {
    if (_running) return;
    _running = true;
    try {
      final history = (await WorkoutHistoryService.getAll())
          .where((e) => e.planId != null)
          .toList();
      final current = <String, String>{
        for (final d in badgeDefs) d.id: d.evaluate(history).currentTier,
      };

      final raw = await SupabaseKV.getString(_key);
      await SupabaseKV.setString(_key, jsonEncode(current));
      // Erster Lauf: nur Stand merken, nicht alle alten Badges aufpoppen lassen
      if (raw == null) return;

      final previous = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final found = <BadgeUnlock>[];
      for (final d in badgeDefs) {
        final now = current[d.id] ?? '';
        final before = (previous[d.id] as String?) ?? '';
        if (now.isNotEmpty && now != before) {
          found.add(BadgeUnlock(d, now, before.isNotEmpty));
        }
      }
      if (found.isNotEmpty) {
        unlocks.value = [...unlocks.value, ...found];
      }
    } catch (e) {
      debugPrint('BadgeWatcher: $e');
    } finally {
      _running = false;
    }
  }
}

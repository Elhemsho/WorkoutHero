import 'package:flutter/foundation.dart';

/// Globaler Kanal: egal wo im Menü man ist, wird darauf gehört.
class LevelUpNotifier {
  static final ValueNotifier<int?> newLevel = ValueNotifier(null);

  static void trigger(int level) {
    newLevel.value = level;
  }
}
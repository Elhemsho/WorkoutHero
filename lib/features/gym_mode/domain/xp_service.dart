import 'package:shared_preferences/shared_preferences.dart';

class LevelInfo {
  final int level;
  final int xpIntoLevel;
  final int xpNeededForLevel;
  LevelInfo(this.level, this.xpIntoLevel, this.xpNeededForLevel);
}

class XpAddResult {
  final int totalXp;
  final bool leveledUp;
  final int newLevel;
  XpAddResult(
      {required this.totalXp, required this.leveledUp, required this.newLevel});
}

class XpService {
  static const _xpKey = 'total_xp';

  // Jedes Level braucht mehr XP als das vorherige: Level 1->2: 100, 2->3: 150, ...
  static int xpRequiredForLevel(int level) => 100 + (level - 1) * 50;

  static Future<int> getTotalXp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_xpKey) ?? 0;
  }

  static LevelInfo levelInfoFor(int totalXp) {
    var level = 1;
    var remaining = totalXp;
    while (remaining >= xpRequiredForLevel(level)) {
      remaining -= xpRequiredForLevel(level);
      level++;
    }
    return LevelInfo(level, remaining, xpRequiredForLevel(level));
  }

  static Future<XpAddResult> addXp(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final oldTotal = prefs.getInt(_xpKey) ?? 0;
    final oldLevel = levelInfoFor(oldTotal).level;
    final newTotal = oldTotal + amount;
    await prefs.setInt(_xpKey, newTotal);
    final newLevel = levelInfoFor(newTotal).level;
    return XpAddResult(
        totalXp: newTotal, leveledUp: newLevel > oldLevel, newLevel: newLevel);
  }

  static Future<bool> isAwarded(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('quest_awarded_$key') ?? false;
  }

  static Future<void> markAwarded(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quest_awarded_$key', true);
  }
}
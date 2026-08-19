class RewardService {
  static String titleForLevel(int level) {
    if (level >= 20) return 'Legende';
    if (level >= 15) return 'Champion';
    if (level >= 10) return 'Athlet';
    if (level >= 5) return 'Kämpfer';
    return 'Anfänger';
  }

  static List<String> rewardsForLevelUp(int level) {
    final rewards = <String>['Badge freigeschaltet: Level $level'];
    if (level == 5 || level == 10 || level == 15 || level == 20) {
      rewards.add('Neuer Titel: ${titleForLevel(level)}');
    }
    return rewards;
  }
}
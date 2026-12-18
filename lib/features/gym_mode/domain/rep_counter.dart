/// State Machine für Wiederholungs-Zählung basierend auf Gelenkwinkel.
/// "down" = Arm gestreckt, "up" = Arm angewinkelt/kontrahiert.
/// Ein Rep zählt beim Übergang down -> up.
/// Um Fehlerkennungen durch Landmark-Rauschen zu vermeiden, muss ein Winkel
/// über mehrere aufeinanderfolgende Frames stabil bleiben, bevor der Stage-
/// Wechsel gezählt wird.
class RepCounter {
  final double extendedThreshold;
  final double contractedThreshold;
  final int stabilityFrames;

  /// Übung startet gebeugt (z.B. Schulterdrücken): dann zählt die
  /// Wiederholung beim Zurückkehren in die gebeugte Startposition.
  final bool startContracted;

  RepCounter({
    this.extendedThreshold = 150,
    this.contractedThreshold = 45,
    this.stabilityFrames = 4,
    this.startContracted = false,
  }) : stage = startContracted ? 'up' : 'down';

  int reps = 0;
  String stage;

  int _consecutiveContracted = 0;
  int _consecutiveExtended = 0;

  double progressFor(double angle) {
    final clamped = angle.clamp(contractedThreshold, extendedThreshold);
    return 1 -
        ((clamped - contractedThreshold) /
            (extendedThreshold - contractedThreshold));
  }

  bool update(double angle) {
    if (angle > extendedThreshold) {
      _consecutiveExtended++;
      _consecutiveContracted = 0;
      if (_consecutiveExtended >= stabilityFrames) {
        stage = 'down';
      }
      return false;
    }

    if (angle < contractedThreshold) {
      _consecutiveContracted++;
      _consecutiveExtended = 0;
      if (_consecutiveContracted >= stabilityFrames && stage == 'down') {
        stage = 'up';
        reps++;
        return true;
      }
      return false;
    }

    // Winkel liegt im Übergangsbereich -> Zähler zurücksetzen,
    // verhindert dass Rauschen um die Schwelle herum fälschlich zählt.
    _consecutiveContracted = 0;
    _consecutiveExtended = 0;
    return false;
  }

  void reset() {
    reps = 0;
    stage = startContracted ? 'up' : 'down';
    _consecutiveContracted = 0;
    _consecutiveExtended = 0;
  }
}
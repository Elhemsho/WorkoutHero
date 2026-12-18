import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'exercise.dart';

enum TrackingMode { dualIndependent, singleAverage }

/// Kamera-Ausrichtung, die für eine Übung empfohlen wird.
enum CameraView { front, side }

class ExerciseTrackingConfig {
  final TrackingMode mode;
  final PoseLandmarkType leftA, leftB, leftC;
  final PoseLandmarkType rightA, rightB, rightC;
  final double extendedThreshold;
  final double contractedThreshold;
  final double minConfidence;
  final int stabilityFrames;

  /// true = Übung startet in der gebeugten Position (z.B. Schulterdrücken).
  /// Dann zählt die Wiederholung beim Zurückkehren in die Startposition.
  final bool startContracted;

  final CameraView view;

  const ExerciseTrackingConfig({
    required this.mode,
    required this.leftA,
    required this.leftB,
    required this.leftC,
    required this.rightA,
    required this.rightB,
    required this.rightC,
    required this.extendedThreshold,
    required this.contractedThreshold,
    this.minConfidence = 0.6,
    this.stabilityFrames = 3,
    this.startContracted = false,
    this.view = CameraView.front,
  });
}

// --- Bausteine: welcher Gelenkwinkel gemessen wird ---

// Ellbogen: Schulter – Ellbogen – Handgelenk
const _elbowL = [PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist];
const _elbowR = [PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist];

// Knie: Hüfte – Knie – Knöchel
const _kneeL = [PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle];
const _kneeR = [PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle];

// Hüfte: Schulter – Hüfte – Knie
const _hipL = [PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee];
const _hipR = [PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee];

// Sprunggelenk: Knie – Knöchel – Fußspitze
const _ankleL = [PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle, PoseLandmarkType.leftFootIndex];
const _ankleR = [PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle, PoseLandmarkType.rightFootIndex];

// Schulteröffnung: gegenüberliegende Schulter – Schulter – Handgelenk
const _flyL = [PoseLandmarkType.rightShoulder, PoseLandmarkType.leftShoulder, PoseLandmarkType.leftWrist];
const _flyR = [PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder, PoseLandmarkType.rightWrist];

ExerciseTrackingConfig _cfg({
  required List<PoseLandmarkType> left,
  required List<PoseLandmarkType> right,
  required double extended,
  required double contracted,
  TrackingMode mode = TrackingMode.singleAverage,
  double minConfidence = 0.6,
  int stabilityFrames = 3,
  bool startContracted = false,
  CameraView view = CameraView.front,
}) =>
    ExerciseTrackingConfig(
      mode: mode,
      leftA: left[0],
      leftB: left[1],
      leftC: left[2],
      rightA: right[0],
      rightB: right[1],
      rightC: right[2],
      extendedThreshold: extended,
      contractedThreshold: contracted,
      minConfidence: minConfidence,
      stabilityFrames: stabilityFrames,
      startContracted: startContracted,
      view: view,
    );

/// Übungen ohne Eintrag (Plank, Burpees) haben kein automatisches Zählen –
/// die Reps werden nach dem Satz von Hand eingetragen.
final Map<Exercise, ExerciseTrackingConfig> trackingConfigs = {
  // --- Arme ---
  Exercise.bicepCurls: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 150, contracted: 45,
    mode: TrackingMode.dualIndependent,
    minConfidence: 0.7, stabilityFrames: 4,
  ),
  Exercise.tricepExtension: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 150, contracted: 75,
    view: CameraView.side,
  ),

  // --- Brust ---
  Exercise.pushups: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 145, contracted: 125,
    minConfidence: 0.35, stabilityFrames: 2,
  ),
  Exercise.benchPress: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 150, contracted: 95,
    view: CameraView.side,
  ),
  Exercise.chestFly: _cfg(
    left: _flyL, right: _flyR,
    extended: 150, contracted: 110,
  ),
  Exercise.dips: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 150, contracted: 100,
    view: CameraView.side,
  ),

  // --- Rücken ---
  Exercise.pullUps: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 150, contracted: 85,
  ),
  Exercise.latPulldown: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 150, contracted: 85,
  ),
  Exercise.barbellRow: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 150, contracted: 95,
    view: CameraView.side,
  ),
  Exercise.deadlift: _cfg(
    left: _hipL, right: _hipR,
    extended: 160, contracted: 110,
    view: CameraView.side,
  ),

  // --- Schultern ---
  Exercise.shoulderPress: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 155, contracted: 95,
    startContracted: true,
  ),
  Exercise.overheadPress: _cfg(
    left: _elbowL, right: _elbowR,
    extended: 155, contracted: 95,
    startContracted: true,
  ),

  // --- Beine ---
  Exercise.squats: _cfg(
    left: _kneeL, right: _kneeR,
    extended: 160, contracted: 90,
    view: CameraView.side,
  ),
  Exercise.legPress: _cfg(
    left: _kneeL, right: _kneeR,
    extended: 150, contracted: 100,
    view: CameraView.side,
  ),
  Exercise.legExtension: _cfg(
    left: _kneeL, right: _kneeR,
    extended: 150, contracted: 110,
    startContracted: true,
    view: CameraView.side,
  ),
  Exercise.legCurl: _cfg(
    left: _kneeL, right: _kneeR,
    extended: 150, contracted: 100,
    view: CameraView.side,
  ),
  Exercise.calfRaise: _cfg(
    left: _ankleL, right: _ankleR,
    extended: 125, contracted: 105,
    startContracted: true,
    minConfidence: 0.5,
    view: CameraView.side,
  ),
  Exercise.gluteBridge: _cfg(
    left: _hipL, right: _hipR,
    extended: 160, contracted: 135,
    startContracted: true,
    view: CameraView.side,
  ),

  // --- Bauch / Ganzkörper ---
  Exercise.mountainClimbers: _cfg(
    left: _hipL, right: _hipR,
    extended: 150, contracted: 100,
    mode: TrackingMode.dualIndependent,
    stabilityFrames: 2,
    view: CameraView.side,
  ),
};

bool hasTracking(Exercise e) => trackingConfigs.containsKey(e);

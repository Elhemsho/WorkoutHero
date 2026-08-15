import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'exercise.dart';

enum TrackingMode { dualIndependent, singleAverage }

class ExerciseTrackingConfig {
  final TrackingMode mode;
  final PoseLandmarkType leftA, leftB, leftC;
  final PoseLandmarkType rightA, rightB, rightC;
  final double extendedThreshold;
  final double contractedThreshold;
  final double minConfidence;
  final int stabilityFrames;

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
    this.minConfidence = 0.7,
    this.stabilityFrames = 4,
  });
}

final Map<Exercise, ExerciseTrackingConfig> trackingConfigs = {
  Exercise.bicepCurls: const ExerciseTrackingConfig(
    mode: TrackingMode.dualIndependent,
    leftA: PoseLandmarkType.leftShoulder,
    leftB: PoseLandmarkType.leftElbow,
    leftC: PoseLandmarkType.leftWrist,
    rightA: PoseLandmarkType.rightShoulder,
    rightB: PoseLandmarkType.rightElbow,
    rightC: PoseLandmarkType.rightWrist,
    extendedThreshold: 150,
    contractedThreshold: 45,
  ),
  Exercise.pushups: const ExerciseTrackingConfig(
  mode: TrackingMode.singleAverage,
  leftA: PoseLandmarkType.leftShoulder,
  leftB: PoseLandmarkType.leftElbow,
  leftC: PoseLandmarkType.leftWrist,
  rightA: PoseLandmarkType.rightShoulder,
  rightB: PoseLandmarkType.rightElbow,
  rightC: PoseLandmarkType.rightWrist,
  extendedThreshold: 145,
  contractedThreshold: 125, // Mittelweg zwischen 90 und 110
  minConfidence: 0.35,       // zurück von 0.4
  stabilityFrames: 2,       // zurück von 3, stabiler gegen Rauschen
),
  Exercise.squats: const ExerciseTrackingConfig(
    mode: TrackingMode.singleAverage,
    leftA: PoseLandmarkType.leftHip,
    leftB: PoseLandmarkType.leftKnee,
    leftC: PoseLandmarkType.leftAnkle,
    rightA: PoseLandmarkType.rightHip,
    rightB: PoseLandmarkType.rightKnee,
    rightC: PoseLandmarkType.rightAnkle,
    extendedThreshold: 160,
    contractedThreshold: 90,
    minConfidence: 0.6,
  ),
};
import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Berechnet den Winkel (in Grad) am mittleren Punkt b,
/// gebildet aus den drei Landmarks a-b-c (z.B. Schulter-Ellbogen-Handgelenk).
/// Basis für spätere Rep-Erkennung (z.B. Bizeps Curl: Winkel < 40° = "oben").
double calculateAngle(PoseLandmark a, PoseLandmark b, PoseLandmark c) {
  final radians = atan2(c.y - b.y, c.x - b.x) - atan2(a.y - b.y, a.x - b.x);
  var angle = (radians * 180.0 / pi).abs();
  if (angle > 180) angle = 360 - angle;
  return angle;
}
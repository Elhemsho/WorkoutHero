class SetResult {
  final int leftReps;
  final int rightReps;
  final Duration duration;

  const SetResult({
    required this.leftReps,
    required this.rightReps,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
        'leftReps': leftReps,
        'rightReps': rightReps,
        'durationMs': duration.inMilliseconds,
      };

  factory SetResult.fromJson(Map<String, dynamic> json) => SetResult(
        leftReps: json['leftReps'] as int,
        rightReps: json['rightReps'] as int,
        duration: Duration(milliseconds: json['durationMs'] as int),
      );
}
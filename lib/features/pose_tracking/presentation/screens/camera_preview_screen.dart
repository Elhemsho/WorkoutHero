import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../widgets/pose_painter.dart';
import '../widgets/rep_counter_overlay.dart';
import '../../../gym_mode/presentation/widgets/workout_stats_bar.dart';
import '../../domain/pose_math.dart';
import '../../../gym_mode/domain/rep_counter.dart';
import '../../../gym_mode/domain/workout_config.dart';
import '../../../gym_mode/domain/set_result.dart';
import '../../../gym_mode/domain/exercise_tracking_config.dart';
import '../../../gym_mode/domain/workout_session.dart';
import '../../../gym_mode/presentation/screens/workout_summary_screen.dart';
import '../../../gym_mode/presentation/screens/plan_summary_screen.dart';
import '../../../gym_mode/presentation/screens/plan_progress_screen.dart';
import '../../../../core/user_prefs_service.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../gym_mode/domain/exercise.dart';
import '../../../gym_mode/presentation/widgets/exercise_info_dialog.dart';

enum _WorkoutPhase { idle, countdown, active, resting }

class CameraPreviewScreen extends StatefulWidget {
  final WorkoutConfig config;
  final WorkoutSession? session;


  CameraPreviewScreen({super.key, required this.config, this.session});

  @override
  State<CameraPreviewScreen> createState() => _CameraPreviewScreenState();
}

// NACHHER (Richtig):
class _CameraPreviewScreenState extends State<CameraPreviewScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer(); // <-- HIER HINZUFEGEN!
  CameraController? _controller;
  bool _initialized = false;
  bool _isDetecting = false;
  bool _soundEnabled = true;

  final _poseDetector = PoseDetector(
    options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
  );

  late final ExerciseTrackingConfig _cfg;
  late final bool _trackingAvailable;
  late final RepCounter _leftCounter;
  late final RepCounter _rightCounter;
  double? _smoothedLeftAngle;
  double? _smoothedRightAngle;

  bool get _isDual => _cfg.mode == TrackingMode.dualIndependent;

  Pose? _detectedPose;

  final _stopwatch = Stopwatch();
  Timer? _uiTimer;
  Timer? _countdownTimer;
  Timer? _restTimer;

  _WorkoutPhase _phase = _WorkoutPhase.idle;
  int _countdownValue = 3;
  int _restSecondsLeft = 120;

  int _currentSetIndex = 0;
  final List<SetResult> _completedSets = [];
  bool _targetReachedThisSet = false;
  bool _showMotivationPopup = false;
  bool _paused = false;

  DateTime? _workoutStartTime;

  bool get _isLastSet => _currentSetIndex + 1 >= widget.config.sets;

  @override
  void initState() {
    super.initState();
    _trackingAvailable = hasTracking(widget.config.exercise);
    _cfg = trackingConfigs[widget.config.exercise] ?? trackingConfigs[Exercise.squats]!;
    _leftCounter = RepCounter(
      extendedThreshold: _cfg.extendedThreshold,
      contractedThreshold: _cfg.contractedThreshold,
      stabilityFrames: _cfg.stabilityFrames,
      startContracted: _cfg.startContracted,
    );
    _rightCounter = RepCounter(
      extendedThreshold: _cfg.extendedThreshold,
      contractedThreshold: _cfg.contractedThreshold,
      stabilityFrames: _cfg.stabilityFrames,
      startContracted: _cfg.startContracted,
    );
    UserPrefsService.getSoundEnabled().then((v) {
  if (mounted) setState(() => _soundEnabled = v);
});
    _initCamera();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showCameraHintOnce());
  }

  /// Einmaliger Hinweis vor der allerersten Übung.
  Future<void> _showCameraHintOnce() async {
    if (await UserPrefsService.getFlag('camera_hint_seen')) return;
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17171F),
        title: const Row(
          children: [
            Icon(Icons.videocam_outlined, color: Colors.cyanAccent),
            SizedBox(width: 10),
            Text('Kurz vorab', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          '• Die Kamera erkennt deine Bewegungen nur auf deinem Handy – es wird nichts aufgenommen oder hochgeladen.\n\n'
          '• Stell das Handy stabil auf, sodass dein ganzer Körper im Bild ist.\n\n'
          '• Über das ? oben rechts siehst du, ob von vorne oder von der Seite gefilmt wird.\n\n'
          '• Falsch gezählt? Du kannst die Reps danach korrigieren.',
          style: TextStyle(color: Colors.white70, height: 1.35),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Verstanden'),
          ),
        ],
      ),
    );
    await UserPrefsService.setFlag('camera_hint_seen');
  }

  void _togglePause() {
    if (_phase != _WorkoutPhase.active) return;
    setState(() {
      _paused = !_paused;
      if (_paused) {
        _stopwatch.stop();
      } else {
        // Glättung neu starten, damit die Pause keine Wiederholung auslöst
        _smoothedLeftAngle = null;
        _smoothedRightAngle = null;
        _stopwatch.start();
      }
    });
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    await _controller!.initialize();
    if (!mounted) return;
    setState(() => _initialized = true);

    _controller!.startImageStream(_processCameraImage);
  }

  void _startCountdown() {
    setState(() {
      _phase = _WorkoutPhase.countdown;
      _countdownValue = 3;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownValue <= 1) {
        timer.cancel();
        _beginSet();
      } else {
        setState(() => _countdownValue--);
      }
    });
  }

  void _beginSet() {
    _workoutStartTime ??= DateTime.now();
    _leftCounter.reset();
    _rightCounter.reset();
    _smoothedLeftAngle = null;
    _smoothedRightAngle = null;
    _targetReachedThisSet = false;
    _showMotivationPopup = false;
    _stopwatch
      ..reset()
      ..start();
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    setState(() => _phase = _WorkoutPhase.active);
  }

  void _finishCurrentSet() {
    _paused = false;
    _stopwatch.stop();
    _uiTimer?.cancel();

    final leftReps = _leftCounter.reps;
    final rightReps = _isDual ? _rightCounter.reps : 0;

    _completedSets.add(SetResult(
      leftReps: leftReps,
      rightReps: rightReps,
      duration: _stopwatch.elapsed,
    ));

    if (_isLastSet) {
      _goToSummary();
      return;
    }

    _currentSetIndex++;
    setState(() {
      _phase = _WorkoutPhase.resting;
      _restSecondsLeft = widget.config.restSeconds;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restSecondsLeft <= 1) {
        timer.cancel();
        _startCountdown();
      } else {
        setState(() => _restSecondsLeft--);
      }
    });
  }

  void _skipRest() {
    _restTimer?.cancel();
    _startCountdown();
  }

  void _abortWorkout() {
    _stopwatch.stop();
    _uiTimer?.cancel();
    _countdownTimer?.cancel();
    _restTimer?.cancel();

    if (widget.session != null) {
  Builder(builder: (context) {
    final isLastInPlan = widget.session!.results.keys.length ==
        widget.session!.exercises.length;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => isLastInPlan
                  ? PlanSummaryScreen.live(session: widget.session!)
                  : PlanProgressScreen(session: widget.session!),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8E2DE2),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          isLastInPlan ? 'Training beenden' : 'Weiter zum Trainingsplan',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  });
}else {
      final totalElapsed = _workoutStartTime != null
          ? DateTime.now().difference(_workoutStartTime!)
          : Duration.zero;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => WorkoutSummaryScreen(
            config: widget.config,
            completedSets: _completedSets,
            totalElapsed: totalElapsed,
            session: null,
          ),
        ),
      );
    }
  }

  Future<void> _confirmAbort() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17171F),
        title: const Text('Training beenden?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'Willst du wirklich das Training beenden? Der Fortschritt der aktuellen Übung geht verloren.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Beenden',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true) _abortWorkout();
  }

  void _goToSummary() {
  if (widget.session != null) {
    widget.session!.results[widget.config.exercise] = List.of(_completedSets);
  }

  final totalElapsed = _workoutStartTime != null
      ? DateTime.now().difference(_workoutStartTime!)
      : Duration.zero;

  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => WorkoutSummaryScreen(
        config: widget.config,
        completedSets: _completedSets,
        totalElapsed: totalElapsed,
        session: widget.session,
      ),
    ),
  );
}

  double? _confidentAngle(
    Pose pose,
    PoseLandmarkType a,
    PoseLandmarkType b,
    PoseLandmarkType c,
  ) {
    final pa = pose.landmarks[a];
    final pb = pose.landmarks[b];
    final pc = pose.landmarks[c];
    if (pa == null || pb == null || pc == null) return null;

    final avgConfidence = (pa.likelihood + pb.likelihood + pc.likelihood) / 3;
    if (avgConfidence < _cfg.minConfidence) return null;

    return calculateAngle(pa, pb, pc);
  }

  Future<void> _toggleSound() async {
    final v = !_soundEnabled;
    setState(() => _soundEnabled = v);
    await UserPrefsService.setSoundEnabled(v);
  }

  void _playRepSound() async {
  if (!_soundEnabled) return;
  await _audioPlayer.play(AssetSource('sounds/rep_beep.mp3'));
  HapticFeedback.mediumImpact();
}

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isDetecting) return;
    _isDetecting = true;

    try {
      final inputImage = _buildInputImage(image);
      if (inputImage != null) {
        final poses = await _poseDetector.processImage(inputImage);
        if (mounted && poses.isNotEmpty) {
          final pose = poses.first;

          if (_phase == _WorkoutPhase.active &&
              !_paused &&
              _trackingAvailable) {
            final rawLeft =
                _confidentAngle(pose, _cfg.leftA, _cfg.leftB, _cfg.leftC);
            final rawRight =
                _confidentAngle(pose, _cfg.rightA, _cfg.rightB, _cfg.rightC);

            if (_isDual) {
              if (rawLeft != null) {
                _smoothedLeftAngle = _smoothedLeftAngle == null
                    ? rawLeft
                    : (_smoothedLeftAngle! * 0.7 + rawLeft * 0.3);
                if (_leftCounter.update(_smoothedLeftAngle!)) _playRepSound();
              }
              if (rawRight != null) {
                _smoothedRightAngle = _smoothedRightAngle == null
                    ? rawRight
                    : (_smoothedRightAngle! * 0.7 + rawRight * 0.3);
                if (_rightCounter.update(_smoothedRightAngle!)) {
                  _playRepSound();
                }
              }

              if (!_targetReachedThisSet &&
                  _leftCounter.reps >= widget.config.targetReps &&
                  _rightCounter.reps >= widget.config.targetReps) {
                _targetReachedThisSet = true;
                if (_isLastSet) {
                  setState(() => _showMotivationPopup = true);
                } else {
                  _finishCurrentSet();
                }
              }
            } else {
              double? avg;
              if (rawLeft != null && rawRight != null) {
                avg = (rawLeft + rawRight) / 2;
              } else if (rawLeft != null) {
                avg = rawLeft;
              } else if (rawRight != null) {
                avg = rawRight;
              }

              if (avg != null) {
                _smoothedLeftAngle = _smoothedLeftAngle == null
                    ? avg
                    : (_smoothedLeftAngle! * 0.7 + avg * 0.3);
                if (_leftCounter.update(_smoothedLeftAngle!)) {
                  _playRepSound();
                }
              }

              if (!_targetReachedThisSet &&
                  _leftCounter.reps >= widget.config.targetReps) {
                _targetReachedThisSet = true;
                if (_isLastSet) {
                  setState(() => _showMotivationPopup = true);
                } else {
                  _finishCurrentSet();
                }
              }
            }
          }

          setState(() => _detectedPose = pose);
        }
      }
    } catch (e) {
      debugPrint('Pose detection error: $e');
    } finally {
      _isDetecting = false;
    }
  }

  InputImage? _buildInputImage(CameraImage image) {
    final camera = _controller!.description;
    final rotation =
        InputImageRotationValue.fromRawValue(camera.sensorOrientation);
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    return InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    _countdownTimer?.cancel();
    _restTimer?.cancel();
    _controller?.dispose();
    _poseDetector.close();
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    Widget scaffold;

    if (!_initialized || _controller == null) {
      scaffold = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else {
      final bottomSafe = MediaQuery.of(context).padding.bottom;

      scaffold = Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(_controller!),
            if (_detectedPose != null && _phase != _WorkoutPhase.resting)
              CustomPaint(
                painter: PosePainter(
                  pose: _detectedPose!,
                  imageSize: Size(
                    _controller!.value.previewSize!.height,
                    _controller!.value.previewSize!.width,
                  ),
                ),
              ),

            // NEU: nur bei idle ein Icon (Pfeil zurück), sonst gar keins
            if (_phase == _WorkoutPhase.idle)
              Positioned(
                top: 48,
                left: 20,
                child: _CircleIconButton(
                  icon: Icons.arrow_back,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),

            if (_phase == _WorkoutPhase.active ||
                _phase == _WorkoutPhase.resting) ...[
              Positioned(
                top: 48,
                left: 20,
                child: _CircleIconButton(
                  icon: _soundEnabled ? Icons.volume_up : Icons.volume_off,
                  onTap: _toggleSound,
                ),
              ),
            ],

            if (_phase != _WorkoutPhase.countdown)
              Positioned(
                top: 48,
                right: 20,
                child: _CircleIconButton(
                  icon: Icons.help_outline,
                  onTap: () =>
                      showExerciseInfoDialog(context, widget.config.exercise),
                ),
              ),

            if (_phase == _WorkoutPhase.active && !_trackingAvailable)
              Positioned(
                top: 140,
                left: 24,
                right: 24,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.6)),
                  ),
                  child: const Text(
                    'Für diese Übung gibt es noch kein automatisches Zählen. '
                    'Mach deinen Satz, tipp auf "Übung beenden" und trag die Reps danach ein.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),

            if (_phase == _WorkoutPhase.active) ...[
              Positioned(
                top: 48,
                left: 76,
                right: 76,
                child: Column(
                  children: [
                    _SetBadge(
                      current: _currentSetIndex + 1,
                      total: widget.config.sets,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ziel: ${widget.config.targetReps} Wdh.',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                      ),
                    ),
                  ],
                ),
              ),
              if (!_trackingAvailable)
                const SizedBox.shrink()
              else if (_isDual) ...[
                Positioned(
                  top: 130,
                  left: 20,
                  child: RepCounterOverlay(
                    reps: _leftCounter.reps,
                    stage: _leftCounter.stage,
                    label: 'LINKS',
                  ),
                ),
                Positioned(
                  top: 130,
                  right: 20,
                  child: RepCounterOverlay(
                    reps: _rightCounter.reps,
                    stage: _rightCounter.stage,
                    label: 'RECHTS',
                  ),
                ),
              ] else
                Positioned(
                  top: 130,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: RepCounterOverlay(
                      reps: _leftCounter.reps,
                      stage: _leftCounter.stage,
                      label: 'REPS',
                    ),
                  ),
                ),
              WorkoutStatsBar(
                elapsed: _stopwatch.elapsed,
                bottomOffset: 110 + bottomSafe,
              ),
            ],

            if (_phase == _WorkoutPhase.countdown)
              Container(
                color: Colors.black54,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Text(
                      '$_countdownValue',
                      key: ValueKey(_countdownValue),
                      style: const TextStyle(
                        fontSize: 120,
                        fontWeight: FontWeight.w900,
                        color: Colors.cyanAccent,
                      ),
                    ),
                  ),
                ),
              ),

            if (_phase == _WorkoutPhase.resting)
              Container(
                color: const Color(0xFF0D0D12),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'PAUSE',
                        style: TextStyle(
                          color: Colors.white54,
                          letterSpacing: 4,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _formatDuration(Duration(seconds: _restSecondsLeft)),
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                          color: Colors.cyanAccent,
                        ),
                      ),
                      const SizedBox(height: 32),
                      OutlinedButton(
                        onPressed: _skipRest,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text('Überspringen'),
                      ),
                    ],
                  ),
                ),
              ),

            if (_phase == _WorkoutPhase.active && _paused)
              GestureDetector(
                onTap: _togglePause,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.75),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.pause_circle_outline,
                            color: Colors.cyanAccent, size: 72),
                        SizedBox(height: 12),
                        Text('PAUSIERT',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                letterSpacing: 4,
                                fontWeight: FontWeight.w900)),
                        SizedBox(height: 8),
                        Text('Tippen zum Fortsetzen',
                            style: TextStyle(color: Colors.white60)),
                      ],
                    ),
                  ),
                ),
              ),

            if (_showMotivationPopup)
              Positioned(
                top: 0,
                bottom: 0,
                left: 20,
                right: 20,
                child: Center(child: _MotivationBanner()),
              ),

            if (_phase == _WorkoutPhase.idle ||
                _phase == _WorkoutPhase.active)
              Positioned(
                bottom: 24 + bottomSafe,
                left: 24,
                right: 24,
                child: _phase == _WorkoutPhase.idle
                    ? _ActionButton(
                        label: 'Start',
                        color: const Color(0xFF8E2DE2),
                        onTap: _startCountdown,
                      )
                    : Row(
                        children: [
                          SizedBox(
                            width: 58,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: _togglePause,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF17171F),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: const BorderSide(color: Colors.white24),
                                ),
                                elevation: 6,
                              ),
                              child: Icon(
                                  _paused ? Icons.play_arrow : Icons.pause,
                                  size: 28),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ActionButton(
                              label: 'Übung beenden',
                              color: (_isLastSet && _targetReachedThisSet)
                                  ? Colors.green
                                  : Colors.orange,
                              onTap: _finishCurrentSet,
                            ),
                          ),
                        ],
                      ),
              ),
          ],
        ),
      );
    }

    return PopScope(
      // NEU: nur bei idle darf normal zurückgegangen werden,
      // bei aktivem Training immer erst Bestätigung
      canPop: _phase == _WorkoutPhase.idle,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmAbort();
      },
      child: scaffold,
    );
  }
}

class _SetBadge extends StatelessWidget {
  final int current;
  final int total;

  const _SetBadge({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        'SATZ $current / $total',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _MotivationBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade700,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.redAccent, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.5),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.local_fire_department, color: Colors.white, size: 32),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              'ÜBUNG GESCHAFFT!\nZieh jetzt bis zum Muskelversagen durch!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 19,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black45,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}
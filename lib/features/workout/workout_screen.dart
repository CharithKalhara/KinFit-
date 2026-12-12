import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../app/theme.dart';
import '../../app/app_settings.dart';
import '../../core/widgets/kinfit_widgets.dart';
import '../exercises/exercise.dart';
import '../pose_detection/pose_detection_service.dart';
import '../pose_detection/skeleton_painter.dart';
import 'exercise_rules.dart';
import 'movement_engine.dart';
import 'workout_history.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({
    super.key,
    required this.exercise,
    required this.accountUid,
    this.startWhenTracked = false,
  });
  final String accountUid;
  final Exercise exercise;
  final bool startWhenTracked;
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  final _poseService = PoseDetectionService();
  StreamSubscription<PoseFrame?>? _poseSubscription;
  PoseFrame? _pose;
  late final ExerciseRule _rule;
  late final MovementEngine _movement;
  MovementUpdate? _movementUpdate;
  Timer? _timer;
  int _seconds = 0;
  bool _loading = false,
      _running = false,
      _paused = false,
      _cameraReady = false,
      _finishing = false;
  bool _appForeground = true, _reopenCameraOnResume = false;
  int _cameraRequestId = 0;
  Future<void> _cameraStartup = Future<void>.value();
  Future<void> _cameraDisposal = Future<void>.value();
  final FlutterTts _tts = FlutterTts();
  MovementPhase? _spokenPhase;
  DateTime _lastSpoken = DateTime.fromMillisecondsSinceEpoch(0);
  String? _cameraError;
  late bool _startWhenTracked;
  bool get _hasTracking => (_pose?.confidence ?? 0) >= .55;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _rule = ruleFor(widget.exercise);
    _movement = MovementEngine(
      readyAngle: _rule.readyAngle,
      bottomAngle: _rule.bottomAngle,
      initialPhase: widget.exercise.id.startsWith('chair-stand')
          ? MovementPhase.bottom
          : MovementPhase.waiting,
    );
    _startWhenTracked = widget.startWhenTracked;
    if (_startWhenTracked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openCamera());
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The native camera permission dialog can make the app inactive.
    // Release the camera when the app is actually hidden or backgrounded.
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _appForeground = false;
      _reopenCameraOnResume =
          _reopenCameraOnResume || _camera != null || _loading;
      ++_cameraRequestId; // Invalidate an initialize operation still in flight.
      final camera = _camera;
      _camera = null;
      if (mounted) {
        setState(() {
          _cameraReady = false;
          _pose = null;
          _loading = false;
          _paused = true;
          _timer?.cancel();
        });
      }
      unawaited(_releaseCamera(camera));
    } else if (state == AppLifecycleState.resumed) {
      _appForeground = true;
      if (_reopenCameraOnResume && mounted) {
        _reopenCameraOnResume = false;
        unawaited(_openCamera());
      }
    }
  }

  bool _poseServiceReady = false;

  bool get _seatedMobility => const {
    'seated-knee-extension',
    'seated-hip-march',
    'seated-elbow-bend',
  }.contains(widget.exercise.id);

  bool get _requiresFullBody =>
      !_seatedMobility &&
      widget.exercise.id != 'bicep-curl' &&
      widget.exercise.id != 'wall-push-up' &&
      widget.exercise.id != 'push-up';

  Future<void> _openCamera({CameraDescription? preferredCamera}) async {
    if (_loading || !mounted) return;
    final requestId = ++_cameraRequestId;
    final previousStartup = _cameraStartup;
    final startupDone = Completer<void>();
    _cameraStartup = startupDone.future;
    setState(() {
      _loading = true;
      _cameraError = null;
      _pose = null;
    });
    CameraController? camera;
    try {
      await previousStartup;
      await _cameraDisposal;
      if (!mounted || !_appForeground || requestId != _cameraRequestId) return;
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException(
          'NoCamera',
          'No camera is available on this device.',
        );
      }
      final selected =
          preferredCamera ??
          cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.front,
            orElse: () => cameras.first,
          );
      if (!_poseServiceReady) {
        await _poseService.initialize(
          requireFullBody: _requiresFullBody,
          jointTriples: _seatedMobility
              ? [
                  [_rule.a, _rule.b, _rule.c],
                  [_rule.a + 1, _rule.b + 1, _rule.c + 1],
                ]
              : null,
        );
        _poseServiceReady = true;
        _poseSubscription = _poseService.frames.listen((frame) {
          if (!mounted) return;
          setState(() {
            _pose = frame;
            if (_running && !_paused && frame != null) {
              _movementUpdate = _analyze(frame);
              _speakPhase(_movementUpdate!.phase);
            }
          });
          _maybeStartSession();
          if (_running &&
              !_paused &&
              _movementUpdate?.repetitions != null &&
              _movementUpdate!.repetitions >= widget.exercise.targetReps) {
            unawaited(_finish());
          }
        });
      }
      if (!mounted || !_appForeground || requestId != _cameraRequestId) {
        if (mounted && _appForeground && _reopenCameraOnResume) {
          _reopenCameraOnResume = false;
          setState(() => _loading = false);
          unawaited(_openCamera());
        }
        return;
      }
      camera = CameraController(
        selected,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isIOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.yuv420,
        fps: 20,
      );
      await camera.initialize();
      if (!mounted || !_appForeground || requestId != _cameraRequestId) {
        await _releaseCamera(camera);
        return;
      }
      _camera = camera;
      final activeCamera = camera;
      await activeCamera.startImageStream(
        (frame) => _poseService.addCameraFrame(
          frame,
          _cameraImageRotation(activeCamera),
        ),
      );
      if (!mounted || !_appForeground || requestId != _cameraRequestId) {
        if (identical(_camera, activeCamera)) _camera = null;
        await _releaseCamera(activeCamera);
        return;
      }
      setState(() {
        _cameraReady = true;
        _loading = false;
      });
      _maybeStartSession();
    } on Object catch (error) {
      await _releaseCamera(camera);
      if (identical(_camera, camera)) _camera = null;
      if (mounted && requestId == _cameraRequestId) {
        setState(() {
          _cameraReady = false;
          _cameraError = _cameraMessage(error);
          _loading = false;
        });
      }
    } finally {
      if (!startupDone.isCompleted) startupDone.complete();
    }
  }

  int _cameraImageRotation(CameraController camera) {
    // AVFoundation applies the current interface orientation to iOS image
    // stream buffers. Rotating those a second time breaks landmark tracking.
    if (Platform.isIOS) return 0;

    const rotations = {
      DeviceOrientation.portraitUp: 0,
      DeviceOrientation.landscapeLeft: 90,
      DeviceOrientation.portraitDown: 180,
      DeviceOrientation.landscapeRight: 270,
    };
    final deviceRotation = rotations[camera.value.deviceOrientation] ?? 0;
    final sensor = camera.description.sensorOrientation;
    if (camera.description.lensDirection == CameraLensDirection.front) {
      return (sensor + deviceRotation) % 360;
    }
    return (sensor - deviceRotation + 360) % 360;
  }

  String _cameraMessage(Object error) {
    if (error is CameraException) {
      return switch (error.code) {
        'CameraAccessDenied' ||
        'CameraAccessDeniedWithoutPrompt' ||
        'CameraAccessRestricted' =>
          'Camera access is unavailable. Allow Kinfit to use the camera in your device settings, then try again.',
        'CameraAlreadyInUse' =>
          'The camera is busy in another app. Close that app and try again.',
        _ => error.description ?? error.code,
      };
    }
    return 'Camera or pose tracking could not start. Close other camera apps and try again.';
  }

  Future<void> _releaseCamera(CameraController? camera) {
    if (camera == null) return _cameraDisposal;
    _cameraDisposal = _cameraDisposal.then((_) => _disposeCamera(camera));
    return _cameraDisposal;
  }

  Future<void> _disposeCamera(CameraController camera) async {
    try {
      if (camera.value.isStreamingImages) await camera.stopImageStream();
    } on Object {
      // The native camera may already have stopped while the app was inactive.
    }
    try {
      await camera.dispose();
    } on Object {
      // Disposal is best-effort so a later camera start can still proceed.
    }
  }

  MovementUpdate _analyze(PoseFrame frame) {
    final left = _angle(frame, _rule.a, _rule.b, _rule.c);
    int mirroredLandmark(int index) => switch (index) {
      11 => 12,
      13 => 14,
      15 => 16,
      23 => 24,
      25 => 26,
      27 => 28,
      31 => 32,
      _ => index,
    };
    final right = _angle(
      frame,
      mirroredLandmark(_rule.a),
      mirroredLandmark(_rule.b),
      mirroredLandmark(_rule.c),
    );
    final candidates = [left, right].where((a) => a.$1 != null).toList();
    if (candidates.isEmpty) {
      return _movement.update(jointAngle: null, confidence: 0);
    }
    final best = candidates.reduce((a, b) => a.$2 >= b.$2 ? a : b);
    final confidence = (frame.confidence + best.$2) / 2;
    return _movement.update(jointAngle: best.$1, confidence: confidence);
  }

  (double?, double) _angle(PoseFrame frame, int a, int b, int c) {
    if ([a, b, c].any((i) => i >= frame.points.length)) return (null, 0);
    final pa = frame.points[a], pb = frame.points[b], pc = frame.points[c];
    final confidence = [
      pa.confidence,
      pb.confidence,
      pc.confidence,
    ].reduce((x, y) => x < y ? x : y);
    if (confidence < .55) return (null, confidence);
    return (
      JointAngle.between(
        ax: pa.x,
        ay: pa.y,
        bx: pb.x,
        by: pb.y,
        cx: pc.x,
        cy: pc.y,
      ),
      confidence,
    );
  }

  void _maybeStartSession() {
    if (_startWhenTracked && _cameraReady && _appForeground && _hasTracking) {
      _startSession();
    }
  }

  void _startSession() {
    if (!_cameraReady || !_hasTracking || _running || _finishing) return;
    _startWhenTracked = false;
    setState(() {
      _running = true;
      _paused = false;
      _spokenPhase = null;
      _movement.reset();
      _movementUpdate = null;
      _seconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_running || _paused) return;
      if (widget.exercise.id == 'chair-stand-test' && _seconds >= 29) {
        setState(() => _seconds = 30);
        unawaited(_finish());
      } else {
        setState(() => _seconds++);
      }
    });
    unawaited(
      _say(
        widget.exercise.id == 'chair-stand-test'
            ? 'Rise from the chair when you feel ready.'
            : widget.exercise.id == 'push-up'
            ? 'Find a stable push-up position and keep your shoulders, elbows, and wrists in view.'
            : _seatedMobility
            ? 'Sit comfortably and move when you are ready.'
            : 'Find a comfortable standing position.',
      ),
    );
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _timer?.cancel();
      unawaited(_say('Workout paused. Take your time.'));
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || !_running || _paused) return;
        if (widget.exercise.id == 'chair-stand-test' && _seconds >= 29) {
          setState(() => _seconds = 30);
          unawaited(_finish());
        } else {
          setState(() => _seconds++);
        }
      });
    }
  }

  Future<void> _say(String words) async {
    try {
      if (!appSettings.voiceFeedback) return;
      final now = DateTime.now();
      if (now.difference(_lastSpoken) < const Duration(seconds: 3)) return;
      _lastSpoken = now;
      await _tts.stop();
      await _tts.setSpeechRate(.45);
      await _tts.speak(words);
    } on Object {
      // Speech is optional; visual cues remain available when platform TTS fails.
    }
  }

  void _speakPhase(MovementPhase phase) {
    if (phase == _spokenPhase) return;
    _spokenPhase = phase;
    switch (phase) {
      case MovementPhase.bottom:
        unawaited(
          _say(
            widget.exercise.id == 'push-up'
                ? 'Press back up slowly and with control.'
                : _seatedMobility
                ? 'Return slowly to the starting position.'
                : 'Now rise slowly and with control.',
          ),
        );
      case MovementPhase.ready:
        unawaited(_say('Good. Move at a comfortable pace.'));
      case MovementPhase.waiting:
        break;
      case MovementPhase.lowering:
      case MovementPhase.rising:
        break;
    }
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    _timer?.cancel();
    await _tts.stop();
    final camera = _camera;
    _camera = null;
    await _releaseCamera(camera);
    if (mounted) {
      setState(() {
        _cameraReady = false;
        _running = false;
      });
    }
    final repetitions = _movementUpdate?.repetitions ?? 0;
    await WorkoutHistory.save(
      widget.accountUid,
      WorkoutRecord(
        name: widget.exercise.name,
        repetitions: repetitions,
        seconds: _seconds,
        date: DateTime.now().toIso8601String(),
      ),
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) =>
          Theme.of(context).platform == TargetPlatform.iOS
          ? CupertinoAlertDialog(
              title: Text(
                widget.exercise.id == 'chair-stand-test' && _seconds < 30
                    ? 'Test ended'
                    : 'Session complete',
              ),
              content: Text(
                widget.exercise.id == 'chair-stand-test'
                    ? '$repetitions chair stands in $_seconds seconds. This is an activity measurement, not a medical assessment. Saved on this device.'
                    : '$repetitions ${repetitions == 1 ? 'repetition' : 'repetitions'} Â· ${_formatTime(_seconds)}\nSaved on this device.',
              ),
              actions: [
                CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    context.pop();
                  },
                  child: const Text('Done'),
                ),
              ],
            )
          : AlertDialog(
              icon: const KinfitIcon(
                Icons.check_circle_outline_rounded,
                color: KinfitColors.primary,
                size: 38,
              ),
              title: Text(
                widget.exercise.id == 'chair-stand-test' && _seconds < 30
                    ? 'Test ended'
                    : 'Session complete',
              ),
              content: Text(
                widget.exercise.id == 'chair-stand-test'
                    ? '$repetitions chair stands in $_seconds seconds. This is an activity measurement, not a medical assessment. Saved on this device.'
                    : '$repetitions ${repetitions == 1 ? 'repetition' : 'repetitions'} · ${_formatTime(_seconds)}\nSaved on this device.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    context.pop();
                  },
                  child: const Text('Done'),
                ),
              ],
            ),
    );
  }

  String _trackingMessage() {
    if (_cameraError != null) return _cameraError!;
    final pose = _pose;
    if (pose == null || pose.confidence < .55) {
      if (_seatedMobility) {
        return 'Use a side view and keep the moving limb in view.';
      }
      return _requiresFullBody
          ? 'Move back until your shoulders, hips, knees, and ankles are in view.'
          : 'Move back until your shoulders, elbows, and wrists are in view.';
    }
    if (!_running) return 'Body in view. Tap start when you feel ready.';
    if (_paused) return 'Paused. Take your time.';
    final update = _movementUpdate;
    if (update == null || update.tracking == TrackingState.unavailable) {
      return 'Tracking unavailable. Adjust your position.';
    }
    if (update.repetitions == 0 && update.phase == MovementPhase.waiting) {
      return widget.exercise.id == 'push-up'
          ? 'Extend your arms to find the starting position.'
          : _seatedMobility
          ? 'Return to the seated starting position.'
          : 'Find a comfortable standing position.';
    }
    if (update.phase == MovementPhase.bottom) {
      return widget.exercise.id == 'push-up'
          ? 'Press back up slowly and with control.'
          : _seatedMobility
          ? 'Return slowly to the starting position.'
          : 'Now rise slowly and with control.';
    }
    return 'Move at a steady, comfortable pace.';
  }

  Color get _trackingColor => _cameraError != null
      ? Colors.red
      : (_pose?.confidence ?? 0) < .55
      ? KinfitColors.trackingWaiting
      : KinfitColors.trackingReady;
  String get _time => _formatTime(
    widget.exercise.id == 'chair-stand-test'
        ? (30 - _seconds).clamp(0, 30)
        : _seconds,
  );
  static String _formatTime(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return KinfitScaffold(
      appBar: KinfitAppBar(
        title: Text(widget.exercise.name),
        useCupertino: Theme.of(context).platform == TargetPlatform.iOS,
        actions: [
          if (_cameraReady && camera != null)
            _navigationAction(
              tooltip: 'Switch camera',
              icon: Icons.cameraswitch_outlined,
              onPressed: _switchCamera,
            ),
          _navigationAction(
            tooltip: 'Stop session',
            icon: Icons.close_rounded,
            onPressed: _confirmStop,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
          children: [
            if (!_cameraReady)
              ..._preparation(context)
            else
              ..._monitor(context, camera!),
          ],
        ),
      ),
    );
  }

  List<Widget> _preparation(BuildContext context) => [
    Text('Set up your space', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 8),
    Text(
      _seatedMobility
          ? 'Place your phone beside the chair so the camera can see the moving limb.'
          : 'Place your phone where you can see yourself from head to feet. A side view works best for this movement.',
      style: Theme.of(context).textTheme.bodyLarge,
    ),
    const SizedBox(height: 18),
    Container(
      height: 225,
      decoration: BoxDecoration(
        color: KinfitColors.softSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: _camera == null
          ? Center(
              child: _loading
                  ? const KinfitProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const KinfitIcon(
                          Icons.camera_alt_outlined,
                          color: KinfitColors.primary,
                          size: 35,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Camera preview appears here',
                          style: TextStyle(color: KinfitColors.muted),
                        ),
                      ],
                    ),
            )
          : CameraPreview(_camera!),
    ),
    const SizedBox(height: 15),
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinfitColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KinfitIcon(
            Icons.lock_outline_rounded,
            color: KinfitColors.primary,
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Frames are processed on this device. KinFit does not save or upload camera video.',
              style: TextStyle(color: KinfitColors.muted, height: 1.4),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 18),
    if (_cameraError != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(_cameraError!, style: const TextStyle(color: Colors.red)),
      ),
    PrimaryButton(
      label: _loading
          ? 'Preparing camera…'
          : _cameraReady
          ? 'Camera ready'
          : 'Enable camera & tracking',
      onPressed: _loading ? null : _openCamera,
      icon: Icons.camera_alt_outlined,
    ),
    const SizedBox(height: 11),
    Text(
      _startWhenTracked
          ? 'The session starts when your movement is in view.'
          : 'The session timer starts when you tap Start session.',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium,
    ),
  ];

  List<Widget> _monitor(BuildContext context, CameraController camera) => [
    ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: AspectRatio(
        aspectRatio: _previewAspectRatio(camera),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.flip(
              flipX:
                  camera.description.lensDirection == CameraLensDirection.front,
              child: CameraPreview(camera),
            ),
            if (_pose != null && _pose!.confidence >= .55)
              CustomPaint(
                painter: SkeletonPainter(
                  _pose!.points,
                  mirrored:
                      camera.description.lensDirection ==
                      CameraLensDirection.front,
                ),
              ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .62),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    KinfitIcon(Icons.circle, color: _trackingColor, size: 9),
                    const SizedBox(width: 7),
                    Text(
                      _pose == null || _pose!.confidence < .55
                          ? 'Finding your pose'
                          : 'Pose tracking',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .67),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _trackingMessage(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.25,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 15),
    Row(
      children: [
        Expanded(
          child: _metric(
            'REPS',
            '${_movementUpdate?.repetitions ?? 0}',
            widget.exercise.id == 'chair-stand-test'
                ? 'COUNT'
                : 'GOAL ${widget.exercise.targetReps}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metric(
            widget.exercise.id == 'chair-stand-test' ? 'LEFT' : 'TIME',
            _time,
            widget.exercise.duration.toUpperCase(),
          ),
        ),
      ],
    ),
    const SizedBox(height: 13),
    Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: KinfitColors.alertSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KinfitIcon(Icons.info_outline, color: Color(0xFFAB6C28)),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Tracking is a movement estimate, not a medical safety assessment. Stop if you feel pain or discomfort.',
              style: TextStyle(
                color: KinfitColors.ink,
                height: 1.35,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 17),
    if (!_running)
      PrimaryButton(
        label: _hasTracking ? 'Start session' : 'Waiting for body tracking',
        onPressed: _hasTracking ? _startSession : null,
        icon: Icons.play_arrow_rounded,
      )
    else
      Row(
        children: [
          Expanded(
            child: PrimaryButton(
              label: _paused ? 'Resume session' : 'Pause session',
              onPressed: _togglePause,
              icon: _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            ),
          ),
          const SizedBox(width: 10),
          if (Theme.of(context).platform == TargetPlatform.iOS)
            CupertinoButton.filled(
              onPressed: _confirmStop,
              padding: EdgeInsets.zero,
              borderRadius: BorderRadius.circular(18),
              child: const SizedBox(
                width: 56,
                height: 56,
                child: Center(child: KinfitIcon(Icons.stop_rounded)),
              ),
            )
          else
            IconButton.filledTonal(
              onPressed: _confirmStop,
              icon: const KinfitIcon(Icons.stop_rounded),
              tooltip: 'End session',
              style: IconButton.styleFrom(fixedSize: const Size(56, 56)),
            ),
        ],
      ),
  ];

  double _previewAspectRatio(CameraController camera) {
    final landscape = switch (camera.value.deviceOrientation) {
      DeviceOrientation.landscapeLeft ||
      DeviceOrientation.landscapeRight => true,
      _ => false,
    };
    final sensorAspectRatio = camera.value.aspectRatio;
    return landscape ? sensorAspectRatio : 1 / sensorAspectRatio;
  }

  Widget _metric(String label, String value, String sub) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: KinfitColors.surface,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: KinfitColors.muted,
            fontSize: 10,
            letterSpacing: 1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: TextStyle(
                color: KinfitColors.ink,
                fontSize: 29,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            const SizedBox(width: 7),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                sub,
                style: TextStyle(color: KinfitColors.muted, fontSize: 10),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Future<void> _switchCamera() async {
    if (_loading || !mounted) return;
    setState(() => _loading = true);
    try {
      final cameras = await availableCameras();
      if (cameras.length < 2) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final current = _camera?.description;
      final next = cameras.firstWhere(
        (c) => c.lensDirection != current?.lensDirection,
        orElse: () => cameras.first,
      );
      final previous = _camera;
      _camera = null;
      setState(() {
        _cameraReady = false;
        _pose = null;
      });
      await _releaseCamera(previous);
      if (mounted && _appForeground) {
        setState(() => _loading = false);
        await _openCamera(preferredCamera: next);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _cameraError = _cameraMessage(error);
        });
      }
    }
  }

  Future<void> _confirmStop() async {
    if (!_running) {
      if (mounted) context.pop();
      return;
    }
    final shouldStop = await showDialog<bool>(
      context: context,
      builder: (dialogContext) =>
          Theme.of(context).platform == TargetPlatform.iOS
          ? CupertinoAlertDialog(
              title: const Text('End this session?'),
              content: const Text(
                'Your counted repetitions will be saved on this device.',
              ),
              actions: [
                CupertinoDialogAction(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Keep going'),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('End session'),
                ),
              ],
            )
          : AlertDialog(
              title: const Text('End this session?'),
              content: const Text(
                'Your counted repetitions will be saved on this device.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Keep going'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('End session'),
                ),
              ],
            ),
    );
    if (shouldStop == true) await _finish();
  }

  Widget _navigationAction({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        onPressed: onPressed,
        child: KinfitIcon(icon, semanticLabel: tooltip),
      );
    }
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: KinfitIcon(icon),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++_cameraRequestId;
    _timer?.cancel();
    unawaited(_poseSubscription?.cancel());
    unawaited(_releaseCamera(_camera));
    unawaited(_poseService.dispose());
    unawaited(_tts.stop());
    super.dispose();
  }
}

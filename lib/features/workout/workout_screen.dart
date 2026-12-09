import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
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
  const WorkoutScreen({super.key, required this.exercise});
  final Exercise exercise;
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> with WidgetsBindingObserver {
  CameraController? _camera;
  final _poseService = PoseDetectionService();
  StreamSubscription<PoseFrame?>? _poseSubscription;
  PoseFrame? _pose;
  late final ExerciseRule _rule;
  late final MovementEngine _movement;
  MovementUpdate? _movementUpdate;
  Timer? _timer;
  int _seconds = 0;
  bool _loading = false, _running = false, _paused = false, _cameraReady = false, _finishing = false;
  final FlutterTts _tts = FlutterTts();
  MovementPhase? _spokenPhase;
  DateTime _lastSpoken = DateTime.fromMillisecondsSinceEpoch(0);
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _rule = ruleFor(widget.exercise);
    _movement = MovementEngine(readyAngle: _rule.readyAngle, bottomAngle: _rule.bottomAngle,
      initialPhase: widget.exercise.id.startsWith('chair-stand') ? MovementPhase.bottom : MovementPhase.waiting);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized) return;
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      unawaited(camera.dispose());
      _camera = null;
      if (mounted) setState(() { _cameraReady = false; _paused = true; _timer?.cancel(); });
    } else if (state == AppLifecycleState.resumed && _poseServiceReady) {
      unawaited(_openCamera());
    }
  }

  bool _poseServiceReady = false;

  Future<void> _openCamera() async {
    if (_loading || !mounted) return;
    setState(() { _loading = true; _cameraError = null; });
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('NoCamera', 'No camera is available on this device.');
      final selected = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
      if (!_poseServiceReady) {
        await _poseService.initialize();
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
          if (_running && !_paused && _movementUpdate?.repetitions != null && _movementUpdate!.repetitions >= widget.exercise.targetReps) {
            unawaited(_finish());
          }
        });
      }
      final camera = CameraController(selected, ResolutionPreset.medium, enableAudio: false,
        imageFormatGroup: Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420,
        fps: 24);
      await camera.initialize();
      if (!mounted) { await camera.dispose(); return; }
      _camera = camera;
      await camera.startImageStream((frame) => _poseService.addCameraFrame(frame, camera.description.sensorOrientation));
      setState(() { _cameraReady = true; _loading = false; });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() { _cameraError = error is CameraException ? error.description ?? error.code : 'Camera or pose tracking could not start.'; _loading = false; });
    }
  }

  MovementUpdate _analyze(PoseFrame frame) {
    final left = _angle(frame, _rule.a, _rule.b, _rule.c);
    int mirroredLandmark(int index) => switch (index) { 11 => 12, 23 => 24, 25 => 26, 27 => 28, _ => index };
    final right = _angle(frame, mirroredLandmark(_rule.a), mirroredLandmark(_rule.b), mirroredLandmark(_rule.c));
    final candidates = [left, right].where((a) => a.$1 != null).toList();
    if (candidates.isEmpty) return _movement.update(jointAngle: null, confidence: 0);
    final best = candidates.reduce((a, b) => a.$2 >= b.$2 ? a : b);
    final confidence = (frame.confidence + best.$2) / 2;
    return _movement.update(jointAngle: best.$1, confidence: confidence);
  }

  (double?, double) _angle(PoseFrame frame, int a, int b, int c) {
    if ([a, b, c].any((i) => i >= frame.points.length)) return (null, 0);
    final pa = frame.points[a], pb = frame.points[b], pc = frame.points[c];
    final confidence = [pa.confidence, pb.confidence, pc.confidence].reduce((x, y) => x < y ? x : y);
    if (confidence < .55) return (null, confidence);
    return (JointAngle.between(ax: pa.x, ay: pa.y, bx: pb.x, by: pb.y, cx: pc.x, cy: pc.y), confidence);
  }

  void _startSession() {
    if (_pose == null || _pose!.confidence < .55) return;
    setState(() { _running = true; _paused = false; _spokenPhase = null; _movement.reset(); _movementUpdate = null; _seconds = 0; });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_running || _paused) return;
      if (widget.exercise.id == 'chair-stand-test' && _seconds >= 29) {
        setState(() => _seconds = 30);
        unawaited(_finish());
      } else {
        setState(() => _seconds++);
      }
    });
    unawaited(_say(widget.exercise.id == 'chair-stand-test' ? 'Rise from the chair when you feel ready.' : 'Find a comfortable standing position.'));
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
      case MovementPhase.bottom: unawaited(_say('Now rise slowly and with control.'));
      case MovementPhase.ready: unawaited(_say('Good. Move at a comfortable pace.'));
      case MovementPhase.waiting: break;
      case MovementPhase.lowering:
      case MovementPhase.rising: break;
    }
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    _timer?.cancel();
    await _tts.stop();
    try { await _camera?.stopImageStream(); } on Object { /* camera may already be closing */ }
    await _camera?.dispose();
    _camera = null;
    if (mounted) setState(() { _cameraReady = false; _running = false; });
    final repetitions = _movementUpdate?.repetitions ?? 0;
    await WorkoutHistory.save(WorkoutRecord(name: widget.exercise.name, repetitions: repetitions,
      seconds: _seconds, date: DateTime.now().toIso8601String()));
    if (!mounted) return;
    await showDialog<void>(context: context, barrierDismissible: false, builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.check_circle_outline_rounded, color: KinfitColors.green, size: 38),
      title: Text(widget.exercise.id == 'chair-stand-test' && _seconds < 30 ? 'Test ended' : 'Session complete'),
      content: Text(widget.exercise.id == 'chair-stand-test'
        ? '$repetitions chair stands in $_seconds seconds. This is an activity measurement, not a medical assessment. Saved on this device.'
        : '$repetitions ${repetitions == 1 ? 'repetition' : 'repetitions'} · ${_formatTime(_seconds)}\nSaved on this device.'),
      actions: [TextButton(onPressed: () { Navigator.pop(dialogContext); context.pop(); }, child: const Text('Done'))]));
  }

  String _trackingMessage() {
    if (_cameraError != null) return _cameraError!;
    final pose = _pose;
    if (pose == null) return 'Step back until your full body is visible.';
    if (pose.confidence < .55) return 'Tracking unavailable. Move into view.';
    if (!_running) return 'Body in view. Tap start when you feel ready.';
    if (_paused) return 'Paused. Take your time.';
    final update = _movementUpdate;
    if (update == null || update.tracking == TrackingState.unavailable) return 'Tracking unavailable. Adjust your position.';
    if (update.repetitions == 0 && update.phase == MovementPhase.waiting) return 'Find a comfortable standing position.';
    if (update.phase == MovementPhase.bottom) return 'Now rise slowly and with control.';
    return 'Move at a steady, comfortable pace.';
  }

  Color get _trackingColor => _cameraError != null ? Colors.red : (_pose?.confidence ?? 0) < .55 ? KinfitColors.orange : KinfitColors.green;
  String get _time => _formatTime(widget.exercise.id == 'chair-stand-test' ? (30 - _seconds).clamp(0, 30) : _seconds);
  static String _formatTime(int seconds) => '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(appBar: AppBar(title: Text(widget.exercise.name), actions: [
      if (_cameraReady && camera != null) IconButton(tooltip: 'Switch camera', onPressed: _switchCamera, icon: const Icon(Icons.cameraswitch_outlined)),
      IconButton(tooltip: 'Stop session', onPressed: _confirmStop, icon: const Icon(Icons.close_rounded)),
    ]), body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 22), children: [
      if (!_cameraReady) ..._preparation(context) else ..._monitor(context, camera!),
    ])));
  }

  List<Widget> _preparation(BuildContext context) => [
    Text('Set up your space', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 8),
    Text('Place your phone where you can see yourself from head to feet. A side view works best for this movement.', style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: 18), Container(height: 225, decoration: BoxDecoration(color: const Color(0xFFE4ECE6), borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias, child: _camera == null ? Center(child: _loading ? const CircularProgressIndicator() : Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.camera_alt_outlined, color: KinfitColors.green, size: 35), const SizedBox(height: 8),
        const Text('Camera preview appears here', style: TextStyle(color: KinfitColors.muted)),
      ])) : CameraPreview(_camera!)),
    const SizedBox(height: 15), Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.lock_outline_rounded, color: KinfitColors.green, size: 19), SizedBox(width: 10),
        Expanded(child: Text('Frames are processed on this device. Kinfit does not save or upload camera video.', style: TextStyle(color: KinfitColors.muted, height: 1.4)))])),
    const SizedBox(height: 18), if (_cameraError != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_cameraError!, style: const TextStyle(color: Colors.red))),
    PrimaryButton(label: _loading ? 'Preparing camera…' : _cameraReady ? 'Camera ready' : 'Enable camera & tracking', onPressed: _loading ? null : _openCamera, icon: Icons.camera_alt_outlined),
    const SizedBox(height: 11), Text('The session timer starts only when you tap Start session.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
  ];

  List<Widget> _monitor(BuildContext context, CameraController camera) => [
    ClipRRect(borderRadius: BorderRadius.circular(23), child: AspectRatio(aspectRatio: camera.value.aspectRatio,
      child: Stack(fit: StackFit.expand, children: [CameraPreview(camera),
      if (_pose != null) CustomPaint(painter: SkeletonPainter(_pose!.points, mirrored: camera.description.lensDirection == CameraLensDirection.front)),
      Positioned(top: 12, left: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8), decoration: BoxDecoration(color: Colors.black.withValues(alpha: .62), borderRadius: BorderRadius.circular(30)),
        child: Row(children: [Icon(Icons.circle, color: _trackingColor, size: 9), const SizedBox(width: 7), Text(_pose == null ? 'Finding your pose' : 'Pose tracking', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))]))),
      Positioned(left: 12, right: 12, bottom: 12, child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black.withValues(alpha: .67), borderRadius: BorderRadius.circular(14)),
        child: Text(_trackingMessage(), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)))),
    ]))),
    const SizedBox(height: 15), Row(children: [Expanded(child: _metric('REPS', '${_movementUpdate?.repetitions ?? 0}', widget.exercise.id == 'chair-stand-test' ? 'COUNT' : 'GOAL ${widget.exercise.targetReps}')), const SizedBox(width: 10), Expanded(child: _metric(widget.exercise.id == 'chair-stand-test' ? 'LEFT' : 'TIME', _time, widget.exercise.duration.toUpperCase()))]),
    const SizedBox(height: 13), Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFFFFF5E9), borderRadius: BorderRadius.circular(16)),
      child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.info_outline, color: Color(0xFFAB6C28)), SizedBox(width: 9), Expanded(child: Text('Tracking is a movement estimate, not a medical safety assessment. Stop if you feel pain or discomfort.', style: TextStyle(color: KinfitColors.ink, height: 1.35, fontSize: 13)))])),
    const SizedBox(height: 17), if (!_running) PrimaryButton(label: _pose != null && _pose!.confidence >= .55 ? 'Start session' : 'Waiting for body tracking', onPressed: _pose != null && _pose!.confidence >= .55 ? _startSession : null, icon: Icons.play_arrow_rounded)
    else Row(children: [Expanded(child: PrimaryButton(label: _paused ? 'Resume session' : 'Pause session', onPressed: _togglePause, icon: _paused ? Icons.play_arrow_rounded : Icons.pause_rounded)), const SizedBox(width: 10),
      IconButton.filledTonal(onPressed: _confirmStop, icon: const Icon(Icons.stop_rounded), tooltip: 'End session', style: IconButton.styleFrom(fixedSize: const Size(56, 56))) ]),
  ];

  Widget _metric(String label, String value, String sub) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: KinfitColors.muted, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w800)), const SizedBox(height: 6),
    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(value, style: const TextStyle(color: KinfitColors.ink, fontSize: 29, fontWeight: FontWeight.w800, height: 1)), const SizedBox(width: 7), Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(sub, style: const TextStyle(color: KinfitColors.muted, fontSize: 10)))]) ]));

  Future<void> _switchCamera() async {
    final cameras = await availableCameras();
    if (cameras.length < 2) return;
    final current = _camera?.description;
    final next = cameras.firstWhere((c) => c.lensDirection != current?.lensDirection, orElse: () => cameras.first);
    await _camera?.stopImageStream();
    await _camera?.dispose();
    setState(() { _camera = null; _cameraReady = false; _pose = null; });
    await _openCameraUsing(next);
  }

  Future<void> _openCameraUsing(CameraDescription description) async {
    final camera = CameraController(description, ResolutionPreset.medium, enableAudio: false,
      imageFormatGroup: Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420, fps: 24);
    try {
      await camera.initialize();
      if (!mounted) { await camera.dispose(); return; }
      _camera = camera;
      await camera.startImageStream((frame) => _poseService.addCameraFrame(frame, camera.description.sensorOrientation));
      setState(() => _cameraReady = true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _cameraError = error.toString());
    }
  }

  Future<void> _confirmStop() async {
    if (!_running) { if (mounted) context.pop(); return; }
    final shouldStop = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('End this session?'), content: const Text('Your counted repetitions will be saved on this device.'),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Keep going')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('End session'))]));
    if (shouldStop == true) await _finish();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    unawaited(_poseSubscription?.cancel());
    unawaited(_camera?.dispose());
    unawaited(_poseService.dispose());
    unawaited(_tts.stop());
    super.dispose();
  }
}

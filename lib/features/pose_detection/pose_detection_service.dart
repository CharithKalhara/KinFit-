import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';

class PosePoint {
  const PosePoint(this.x, this.y, this.confidence);
  final double x;
  final double y;
  final double confidence;
}

class PoseFrame {
  const PoseFrame(this.points, this.confidence);
  final List<PosePoint> points;
  final double confidence;
}

/// Owns the MediaPipe task and camera-frame conversion. Input frames stay on
/// device; only normalized landmarks are emitted to the workout layer.
class PoseDetectionService {
  PoseLandmarker? _landmarker;
  StreamSubscription<PoseLandmarkerResult>? _subscription;
  final _frames = StreamController<PoseFrame?>.broadcast();
  Stream<PoseFrame?> get frames => _frames.stream;
  final Stopwatch _clock = Stopwatch();
  int _lastTimestamp = -1;
  int _lastFrameUs = 0;
  bool _disposed = false;
  bool _requireFullBody = true;
  List<List<int>>? _jointTriples;

  Future<void> initialize({
    bool requireFullBody = true,
    List<List<int>>? jointTriples,
  }) async {
    _jointTriples = jointTriples;
    _requireFullBody = requireFullBody;
    final modelData = await rootBundle.load(
      'assets/mediapipe/pose_landmarker_full.task',
    );
    _landmarker = await PoseLandmarker.create(
      PoseLandmarkerOptions(
        modelBytes: modelData.buffer.asUint8List(
          modelData.offsetInBytes,
          modelData.lengthInBytes,
        ),
        runningMode: RunningMode.liveStream,
        numPoses: 1,
        minPoseDetectionConfidence: .55,
        minPosePresenceConfidence: .55,
        minTrackingConfidence: .55,
      ),
    );
    _subscription = _landmarker!.results.listen(
      _onResult,
      onError: (Object _) {
        if (!_disposed) _frames.add(null);
      },
    );
    _clock.start();
  }

  void addCameraFrame(CameraImage image, int rotationDegrees) {
    final task = _landmarker;
    if (task == null || _disposed) return;
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    if (nowUs - _lastFrameUs < 80000) {
      return; // Cap inference input at 12.5 FPS.
    }
    _lastFrameUs = nowUs;
    final timestamp = _clock.elapsedMilliseconds;
    _lastTimestamp = timestamp > _lastTimestamp
        ? timestamp
        : _lastTimestamp + 1;
    final rgba = _toRgba(image);
    if (rgba == null) {
      _frames.add(null);
      return;
    }
    try {
      task.detectAsync(
        VisionImage.fromPixels(
          pixels: rgba,
          width: image.width,
          height: image.height,
          format: VisionPixelFormat.rgba,
        ),
        timestampMilliseconds: _lastTimestamp,
        rotationDegrees: rotationDegrees,
      );
    } on Object {
      if (!_disposed) _frames.add(null);
    }
  }

  void _onResult(PoseLandmarkerResult result) {
    if (_disposed) return;
    if (result.poseLandmarks.isEmpty) {
      _frames.add(null);
      return;
    }
    final points = result.poseLandmarks.first
        .map((p) => PosePoint(p.x, p.y, p.visibility ?? 0))
        .toList(growable: false);
    bool visible(int index) {
      final point = points[index];
      return point.confidence >= .45 &&
          point.x >= 0 &&
          point.x <= 1 &&
          point.y >= 0 &&
          point.y <= 1;
    }

    double averageConfidence(List<int> indices) =>
        indices.map((i) => points[i].confidence).reduce((a, b) => a + b) /
        indices.length;

    final jointTriples = _jointTriples;
    if (jointTriples != null) {
      final confidence = jointTriples
          .where((side) => side.every(visible))
          .map(averageConfidence)
          .fold<double>(0, math.max);
      _frames.add(PoseFrame(points, confidence));
      return;
    }

    if (_requireFullBody) {
      const required = [11, 12, 23, 24, 25, 26, 27, 28];
      double averageY(List<int> indices) =>
          indices.map((i) => points[i].y).reduce((a, b) => a + b) /
          indices.length;
      final shouldersY = averageY([11, 12]);
      final hipsY = averageY([23, 24]);
      final kneesY = averageY([25, 26]);
      final anklesY = averageY([27, 28]);
      final fullBodyVisible =
          required.every(visible) &&
          anklesY - shouldersY >= .45 &&
          hipsY > shouldersY + .03 &&
          kneesY > hipsY - .05 &&
          anklesY > kneesY - .05;
      final confidence = averageConfidence(required);
      _frames.add(PoseFrame(points, fullBodyVisible ? confidence : 0));
      return;
    }

    const arms = [
      [11, 13, 15],
      [12, 14, 16],
    ];
    double distance(int first, int second) {
      final dx = points[first].x - points[second].x;
      final dy = points[first].y - points[second].y;
      return math.sqrt(dx * dx + dy * dy);
    }

    final shouldersSeparated =
        visible(11) && visible(12) && distance(11, 12) >= .08;
    final armConfidence = arms
        .where(
          (side) =>
              shouldersSeparated &&
              side.every(visible) &&
              distance(side[0], side[1]) >= .055 &&
              distance(side[1], side[2]) >= .055 &&
              distance(side[0], side[2]) >= .13,
        )
        .map(averageConfidence)
        .fold<double>(0, (best, score) => score > best ? score : best);
    _frames.add(PoseFrame(points, armConfidence));
  }

  Uint8List? _toRgba(CameraImage image) {
    if (image.format.group == ImageFormatGroup.bgra8888 &&
        image.planes.isNotEmpty) {
      final plane = image.planes.first;
      final pixelStride = plane.bytesPerPixel ?? 4;
      final out = Uint8List(image.width * image.height * 4);
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          final source = y * plane.bytesPerRow + x * pixelStride;
          if (source + 2 >= plane.bytes.length) return null;
          final target = (y * image.width + x) * 4;
          out[target] = plane.bytes[source + 2];
          out[target + 1] = plane.bytes[source + 1];
          out[target + 2] = plane.bytes[source];
          out[target + 3] = 255;
        }
      }
      return out;
    }
    if (image.format.group != ImageFormatGroup.yuv420 ||
        image.planes.length < 3) {
      return null;
    }
    final yPlane = image.planes[0],
        uPlane = image.planes[1],
        vPlane = image.planes[2];
    final out = Uint8List(image.width * image.height * 4);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final yp = y * yPlane.bytesPerRow + x;
        final uvX = x ~/ 2, uvY = y ~/ 2;
        final up = uvY * uPlane.bytesPerRow + uvX * (uPlane.bytesPerPixel ?? 1);
        final vp = uvY * vPlane.bytesPerRow + uvX * (vPlane.bytesPerPixel ?? 1);
        if (yp >= yPlane.bytes.length ||
            up >= uPlane.bytes.length ||
            vp >= vPlane.bytes.length) {
          return null;
        }
        final yy = yPlane.bytes[yp].toDouble();
        final u = uPlane.bytes[up].toDouble() - 128;
        final v = vPlane.bytes[vp].toDouble() - 128;
        final i = (y * image.width + x) * 4;
        out[i] = (yy + 1.402 * v).round().clamp(0, 255);
        out[i + 1] = (yy - .344136 * u - .714136 * v).round().clamp(0, 255);
        out[i + 2] = (yy + 1.772 * u).round().clamp(0, 255);
        out[i + 3] = 255;
      }
    }
    return out;
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _subscription?.cancel();
    await _landmarker?.dispose();
    await _frames.close();
  }
}

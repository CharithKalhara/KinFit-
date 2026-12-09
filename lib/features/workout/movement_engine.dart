import 'dart:math' as math;

/// Small state machine for supported joint-angle exercises. Angles are measured
/// in degrees; thresholds are coaching defaults that need device validation.
enum MovementPhase { waiting, ready, lowering, bottom, rising }

enum TrackingState { unavailable, visible, correction }

class MovementUpdate {
  const MovementUpdate(this.phase, this.repetitions, this.tracking);
  final MovementPhase phase;
  final int repetitions;
  final TrackingState tracking;
}

class MovementEngine {
  MovementEngine({
    this.readyAngle = 155,
    this.bottomAngle = 105,
    this.minimumConfidence = .55,
    MovementPhase initialPhase = MovementPhase.waiting,
  }) : _phase = initialPhase,
       _initialPhase = initialPhase;
  final double readyAngle, bottomAngle, minimumConfidence;
  final MovementPhase _initialPhase;
  MovementPhase _phase;
  int _repetitions = 0;
  MovementUpdate get current =>
      MovementUpdate(_phase, _repetitions, TrackingState.unavailable);

  MovementUpdate update({
    required double? jointAngle,
    required double confidence,
  }) {
    if (jointAngle == null ||
        confidence < minimumConfidence ||
        jointAngle.isNaN) {
      return MovementUpdate(_phase, _repetitions, TrackingState.unavailable);
    }
    switch (_phase) {
      case MovementPhase.waiting:
        if (jointAngle >= readyAngle) _phase = MovementPhase.ready;
      case MovementPhase.ready:
        if (jointAngle < readyAngle - 8) _phase = MovementPhase.lowering;
      case MovementPhase.lowering:
        if (jointAngle <= bottomAngle) _phase = MovementPhase.bottom;
        if (jointAngle >= readyAngle) _phase = MovementPhase.ready;
      case MovementPhase.bottom:
        if (jointAngle > bottomAngle + 8) _phase = MovementPhase.rising;
      case MovementPhase.rising:
        if (jointAngle >= readyAngle) {
          _repetitions++;
          _phase = MovementPhase.ready;
        } else if (jointAngle <= bottomAngle) {
          _phase = MovementPhase.bottom;
        }
    }
    return MovementUpdate(_phase, _repetitions, TrackingState.visible);
  }

  void reset() {
    _phase = _initialPhase;
    _repetitions = 0;
  }
}

class JointAngle {
  const JointAngle._();
  static double between({
    required double ax,
    required double ay,
    required double bx,
    required double by,
    required double cx,
    required double cy,
  }) {
    final abx = ax - bx, aby = ay - by, cbx = cx - bx, cby = cy - by;
    final dot = abx * cbx + aby * cby;
    final magnitude = (abx * abx + aby * aby) * (cbx * cbx + cby * cby);
    if (magnitude == 0) return 0;
    final cosine = (dot / math.sqrt(magnitude)).clamp(-1.0, 1.0);
    return math.acos(cosine) * 180 / math.pi;
  }
}

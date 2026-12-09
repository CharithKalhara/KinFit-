import 'package:flutter_test/flutter_test.dart';
import 'package:kinfit/features/workout/movement_engine.dart';

void main() {
  group('JointAngle', () {
    test('returns a right angle for perpendicular segments', () {
      expect(JointAngle.between(ax: 0, ay: 0, bx: 0, by: 1, cx: 1, cy: 1), closeTo(90, .001));
    });

    test('returns zero for a missing-length segment', () {
      expect(JointAngle.between(ax: 0, ay: 0, bx: 0, by: 0, cx: 1, cy: 1), 0);
    });
  });

  group('MovementEngine', () {
    test('counts only a complete lower and rise cycle once', () {
      final engine = MovementEngine();
      expect(engine.update(jointAngle: 170, confidence: .9).phase, MovementPhase.ready);
      engine.update(jointAngle: 140, confidence: .9);
      expect(engine.update(jointAngle: 100, confidence: .9).phase, MovementPhase.bottom);
      engine.update(jointAngle: 130, confidence: .9);
      expect(engine.update(jointAngle: 170, confidence: .9).repetitions, 1);
      expect(engine.update(jointAngle: 170, confidence: .9).repetitions, 1);
    });

    test('does not advance on low confidence or missing angles', () {
      final engine = MovementEngine();
      final result = engine.update(jointAngle: 70, confidence: .2);
      expect(result.tracking, TrackingState.unavailable);
      expect(result.repetitions, 0);
      expect(engine.update(jointAngle: null, confidence: 1).repetitions, 0);
    });

    test('chair stand may begin seated and count rising to standing', () {
      final engine = MovementEngine(initialPhase: MovementPhase.bottom);
      expect(engine.update(jointAngle: 90, confidence: .9).repetitions, 0);
      expect(engine.update(jointAngle: 130, confidence: .9).phase, MovementPhase.rising);
      expect(engine.update(jointAngle: 165, confidence: .9).repetitions, 1);
    });

    test('resets count and movement phase', () {
      final engine = MovementEngine();
      engine.update(jointAngle: 170, confidence: .9);
      engine.update(jointAngle: 140, confidence: .9);
      engine.update(jointAngle: 100, confidence: .9);
      engine.update(jointAngle: 130, confidence: .9);
      engine.update(jointAngle: 170, confidence: .9);
      engine.reset();
      expect(engine.current.repetitions, 0);
      expect(engine.current.phase, MovementPhase.waiting);
    });
  });
}

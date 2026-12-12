import '../exercises/exercise.dart';

/// Defaults describe a countable range for a side-on camera view. They are
/// product coaching thresholds, not clinically validated safety limits.
class ExerciseRule {
  const ExerciseRule({
    required this.a,
    required this.b,
    required this.c,
    required this.readyAngle,
    required this.bottomAngle,
    required this.label,
  });
  final int a, b, c;
  final double readyAngle, bottomAngle;
  final String label;
}

ExerciseRule ruleFor(Exercise exercise) => switch (exercise.id) {
  'squat' => const ExerciseRule(
    a: 23,
    b: 25,
    c: 27,
    readyAngle: 155,
    bottomAngle: 105,
    label: 'Knee bend',
  ),
  'chair-stand' => const ExerciseRule(
    a: 23,
    b: 25,
    c: 27,
    readyAngle: 155,
    bottomAngle: 110,
    label: 'Knee bend',
  ),
  'chair-stand-test' => const ExerciseRule(
    a: 23,
    b: 25,
    c: 27,
    readyAngle: 155,
    bottomAngle: 110,
    label: 'Knee bend',
  ),
  'knee-raise' => const ExerciseRule(
    a: 11,
    b: 23,
    c: 25,
    readyAngle: 155,
    bottomAngle: 115,
    label: 'Hip bend',
  ),
  'bicep-curl' => const ExerciseRule(
    a: 11,
    b: 13,
    c: 15,
    readyAngle: 150,
    bottomAngle: 70,
    label: 'Elbow bend',
  ),
  'wall-push-up' => const ExerciseRule(
    a: 11,
    b: 13,
    c: 15,
    readyAngle: 150,
    bottomAngle: 95,
    label: 'Elbow bend',
  ),
  'push-up' => const ExerciseRule(
    a: 11,
    b: 13,
    c: 15,
    readyAngle: 155,
    bottomAngle: 95,
    label: 'Elbow bend',
  ),
  'seated-knee-extension' => const ExerciseRule(
    a: 23,
    b: 25,
    c: 27,
    readyAngle: 150,
    bottomAngle: 95,
    label: 'Knee bend',
  ),
  'seated-hip-march' => const ExerciseRule(
    a: 11,
    b: 23,
    c: 25,
    readyAngle: 85,
    bottomAngle: 65,
    label: 'Hip bend',
  ),
  'seated-elbow-bend' => const ExerciseRule(
    a: 11,
    b: 13,
    c: 15,
    readyAngle: 145,
    bottomAngle: 100,
    label: 'Elbow bend',
  ),
  _ => throw ArgumentError(
    'Exercise is not supported for live monitoring: ${exercise.id}',
  ),
};

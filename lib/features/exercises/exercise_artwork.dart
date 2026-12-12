import 'package:flutter/material.dart';

/// Display artwork is separate from the workout number, so the number can
/// scale with the surrounding text and the full pose stays visible.
class ExerciseArtwork extends StatelessWidget {
  const ExerciseArtwork({
    super.key,
    required this.exerciseId,
    required this.size,
  });

  final String exerciseId;
  final double size;

  static const _illustratedExercises = {
    'squat',
    'knee-raise',
    'chair-stand',
    'bicep-curl',
    'wall-push-up',
    'push-up',
    'seated-knee-extension',
    'seated-hip-march',
    'seated-elbow-bend',
  };

  @override
  Widget build(BuildContext context) {
    if (!_illustratedExercises.contains(exerciseId)) {
      return Icon(Icons.fitness_center_rounded, size: size / 2);
    }
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).ceil().clamp(
      64,
      576,
    );
    // Map the existing icon's shading to burnt orange and peach, keeping
    // its transparent edges and preserving the contrast within the pose.
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        .14,
        .46,
        .05,
        0,
        112,
        .24,
        .82,
        .08,
        0,
        -33,
        .28,
        .95,
        .10,
        0,
        -93,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: Image.asset(
        'assets/pose_icons/$exerciseId.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        cacheWidth: pixels,
        excludeFromSemantics: true,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Exercise pose landmark icon with a workout number badge.
class WorkoutNumber extends StatelessWidget {
  const WorkoutNumber({
    super.key,
    required this.number,
    required this.exerciseId,
    this.size = 52,
    this.semanticLabel,
  });

  final int number;
  final String exerciseId;
  final double size;
  final String? semanticLabel;

  static const _poseImages = <String, String>{
    'squat': 'squat',
    'knee-raise': 'knee-raise',
    'chair-stand': 'chair-stand',
    'bicep-curl': 'bicep-curl',
    'wall-push-up': 'wall-push-up',
    'push-up': 'push-up',
    'seated-knee-extension': 'seated-knee-extension',
    'seated-hip-march': 'seated-hip-march',
    'seated-elbow-bend': 'seated-elbow-bend',
  };

  @override
  Widget build(BuildContext context) {
    final image = _poseImages[exerciseId];
    final pixels = (size * MediaQuery.devicePixelRatioOf(context) * 1.5)
        .round()
        .clamp(128, 1024)
        .toInt();
    final badgeSize = size >= 100 ? 30.0 : 21.0;
    final fontSize = size >= 100 ? 10.0 : 8.0;
    return Semantics(
      label:
          'Workout ${number.toString().padLeft(2, '0')}${semanticLabel == null ? '' : ': $semanticLabel'}',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (image != null)
              Image.asset(
                'assets/pose_icons/$image.png',
                width: size,
                height: size,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                cacheWidth: pixels,
                cacheHeight: pixels,
                excludeFromSemantics: true,
              ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  color: KinfitColors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: KinfitColors.surface, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    number.toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: KinfitColors.surface,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

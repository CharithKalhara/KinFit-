import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'pose_detection_service.dart';

class SkeletonPainter extends CustomPainter {
  const SkeletonPainter(this.points, {this.mirrored = false});
  final List<PosePoint> points;
  final bool mirrored;
  static const _bones = <(int, int)>[
    (11, 12), (11, 13), (13, 15), (12, 14), (14, 16), (11, 23), (12, 24),
    (23, 24), (23, 25), (25, 27), (27, 29), (29, 31), (24, 26), (26, 28), (28, 30), (30, 32),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bone = Paint()..color = KinfitColors.trackingLine..strokeWidth = 4..strokeCap = StrokeCap.round;
    final joint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    Offset point(int i) => Offset((mirrored ? 1 - points[i].x : points[i].x) * size.width, points[i].y * size.height);
    for (final (a, b) in _bones) {
      if (points[a].confidence < .35 || points[b].confidence < .35) continue;
      canvas.drawLine(point(a), point(b), bone);
    }
    for (final index in [11, 12, 13, 14, 15, 16, 23, 24, 25, 26, 27, 28]) {
      if (points[index].confidence >= .35) canvas.drawCircle(point(index), 5, joint);
    }
  }

  @override
  bool shouldRepaint(covariant SkeletonPainter oldDelegate) => !identical(points, oldDelegate.points) || mirrored != oldDelegate.mirrored;
}

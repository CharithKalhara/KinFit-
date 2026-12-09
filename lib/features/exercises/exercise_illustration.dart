import 'package:flutter/material.dart';

/// Scalable, platform-native vector artwork for exercise-specific movement.
/// Android keeps its familiar Material glyphs; iOS uses this richer artwork.
class ExerciseIllustration extends StatelessWidget {
  const ExerciseIllustration({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ExerciseIllustrationPainter(exerciseId),
    size: Size.infinite,
    child: const SizedBox.expand(),
  );
}

class _ExerciseIllustrationPainter extends CustomPainter {
  const _ExerciseIllustrationPainter(this.exerciseId);

  final String exerciseId;

  static const _green = Color(0xFF18765D);
  static const _darkGreen = Color(0xFF145443);
  static const _mint = Color(0xFFD9EEE4);
  static const _lime = Color(0xFFC8E86A);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = size.shortestSide / 100;
    canvas.save();
    canvas.translate(
      (size.width - size.shortestSide) / 2,
      (size.height - size.shortestSide) / 2,
    );
    canvas.scale(scale);

    final bg = Paint()..color = const Color(0xFFEAF4EE);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 100),
        const Radius.circular(23),
      ),
      bg,
    );
    canvas.drawCircle(const Offset(75, 24), 15, Paint()..color = _mint);
    canvas.drawCircle(
      const Offset(20, 78),
      9,
      Paint()..color = _lime.withValues(alpha: .55),
    );

    switch (exerciseId) {
      case 'squat':
        _squat(canvas);
      case 'knee-raise':
        _kneeRaise(canvas);
      case 'chair-stand':
      case 'chair-stand-test':
        _chairStand(canvas);
      case 'bicep-curl':
        _bicepCurl(canvas);
      case 'wall-push-up':
        _wallPushUp(canvas);
      case 'knee-extension':
      case 'seated-knee-extension':
        _kneeExtension(canvas);
      default:
        _standingFigure(canvas);
    }

    canvas.restore();
  }

  void _head(Canvas canvas, Offset center) =>
      canvas.drawCircle(center, 7, Paint()..color = _green);

  void _line(
    Canvas canvas,
    List<Offset> points, {
    double width = 6,
    Color color = _green,
  }) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _weight(Canvas canvas, Offset center) {
    final p = Paint()
      ..color = _darkGreen
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center + const Offset(-10, 0),
      center + const Offset(10, 0),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + const Offset(-10, 0),
          width: 5,
          height: 14,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = _green,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + const Offset(10, 0),
          width: 5,
          height: 14,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = _green,
    );
  }

  void _squat(Canvas canvas) {
    _head(canvas, const Offset(43, 19));
    _line(
      canvas,
      const [Offset(43, 28), Offset(51, 43), Offset(59, 53)],
      width: 8,
      color: _darkGreen,
    );
    _line(canvas, const [Offset(47, 35), Offset(33, 43), Offset(27, 55)]);
    _line(canvas, const [Offset(49, 37), Offset(63, 41), Offset(71, 50)]);
    _line(
      canvas,
      const [Offset(59, 53), Offset(44, 65), Offset(36, 79)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(59, 53), Offset(73, 63), Offset(78, 76)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(26, 83), Offset(80, 83)],
      width: 2,
      color: _lime,
    );
  }

  void _kneeRaise(Canvas canvas) {
    _head(canvas, const Offset(50, 17));
    _line(
      canvas,
      const [Offset(50, 26), Offset(48, 48), Offset(50, 64)],
      width: 8,
      color: _darkGreen,
    );
    _line(canvas, const [Offset(48, 34), Offset(36, 42), Offset(31, 53)]);
    _line(canvas, const [Offset(49, 34), Offset(63, 40), Offset(69, 50)]);
    _line(
      canvas,
      const [Offset(50, 64), Offset(52, 80), Offset(43, 86)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(50, 63), Offset(64, 57), Offset(73, 63), Offset(80, 70)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(28, 88), Offset(76, 88)],
      width: 2,
      color: _lime,
    );
  }

  void _chairStand(Canvas canvas) {
    _line(
      canvas,
      const [Offset(68, 49), Offset(68, 76), Offset(88, 76)],
      width: 5,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(72, 76), Offset(72, 88)],
      width: 4,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(86, 76), Offset(86, 88)],
      width: 4,
      color: _darkGreen,
    );
    _head(canvas, const Offset(44, 21));
    _line(
      canvas,
      const [Offset(44, 30), Offset(48, 48), Offset(62, 55)],
      width: 8,
      color: _darkGreen,
    );
    _line(canvas, const [Offset(47, 38), Offset(35, 48), Offset(29, 60)]);
    _line(canvas, const [Offset(48, 39), Offset(61, 45), Offset(68, 52)]);
    _line(
      canvas,
      const [Offset(61, 55), Offset(73, 56), Offset(80, 66)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(60, 55), Offset(52, 68), Offset(42, 80)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(32, 85), Offset(79, 85)],
      width: 2,
      color: _lime,
    );
  }

  void _bicepCurl(Canvas canvas) {
    _head(canvas, const Offset(50, 17));
    _line(
      canvas,
      const [Offset(50, 26), Offset(50, 51), Offset(50, 66)],
      width: 8,
      color: _darkGreen,
    );
    _line(canvas, const [Offset(48, 34), Offset(36, 42), Offset(38, 28)]);
    _line(canvas, const [Offset(52, 34), Offset(64, 42), Offset(62, 28)]);
    _weight(canvas, const Offset(38, 27));
    _weight(canvas, const Offset(62, 27));
    _line(
      canvas,
      const [Offset(50, 65), Offset(41, 80), Offset(37, 87)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(50, 65), Offset(59, 80), Offset(63, 87)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(32, 90), Offset(69, 90)],
      width: 2,
      color: _lime,
    );
  }

  void _wallPushUp(Canvas canvas) {
    _line(
      canvas,
      const [Offset(83, 20), Offset(83, 86)],
      width: 3,
      color: _lime,
    );
    _head(canvas, const Offset(35, 31));
    _line(
      canvas,
      const [Offset(42, 36), Offset(54, 48), Offset(63, 62)],
      width: 8,
      color: _darkGreen,
    );
    _line(canvas, const [Offset(47, 41), Offset(63, 37), Offset(82, 40)]);
    _line(canvas, const [Offset(50, 47), Offset(66, 47), Offset(82, 48)]);
    _line(
      canvas,
      const [Offset(63, 62), Offset(48, 72), Offset(37, 84)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(63, 62), Offset(72, 74), Offset(78, 85)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(27, 89), Offset(82, 89)],
      width: 2,
      color: _lime,
    );
  }

  void _kneeExtension(Canvas canvas) {
    _line(
      canvas,
      const [Offset(30, 53), Offset(65, 53), Offset(65, 75)],
      width: 5,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(33, 75), Offset(78, 75)],
      width: 5,
      color: _darkGreen,
    );
    _head(canvas, const Offset(45, 20));
    _line(
      canvas,
      const [Offset(45, 29), Offset(43, 45), Offset(49, 53)],
      width: 8,
      color: _darkGreen,
    );
    _line(canvas, const [Offset(43, 36), Offset(32, 43), Offset(29, 52)]);
    _line(canvas, const [Offset(44, 36), Offset(54, 42), Offset(60, 51)]);
    _line(
      canvas,
      const [Offset(49, 53), Offset(55, 65), Offset(76, 65)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(49, 53), Offset(39, 65), Offset(36, 77)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(30, 87), Offset(80, 87)],
      width: 2,
      color: _lime,
    );
  }

  void _standingFigure(Canvas canvas) {
    _head(canvas, const Offset(50, 19));
    _line(
      canvas,
      const [Offset(50, 28), Offset(50, 53), Offset(50, 66)],
      width: 8,
      color: _darkGreen,
    );
    _line(canvas, const [Offset(48, 36), Offset(36, 46), Offset(31, 57)]);
    _line(canvas, const [Offset(52, 36), Offset(64, 46), Offset(69, 57)]);
    _line(
      canvas,
      const [Offset(50, 65), Offset(42, 80), Offset(38, 87)],
      width: 7,
      color: _darkGreen,
    );
    _line(
      canvas,
      const [Offset(50, 65), Offset(58, 80), Offset(62, 87)],
      width: 7,
      color: _darkGreen,
    );
  }

  @override
  bool shouldRepaint(covariant _ExerciseIllustrationPainter oldDelegate) =>
      oldDelegate.exerciseId != exerciseId;
}

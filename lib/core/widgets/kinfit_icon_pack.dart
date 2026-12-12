import 'package:flutter/material.dart';

/// KinFit's rounded outline glyphs, drawn on a 24-point grid.
enum KinfitGlyph {
  today,
  movement,
  progress,
  profile,
  strength,
  walk,
  chair,
  heart,
  shield,
  timer,
  streak,
  repeat;

  static KinfitGlyph? forIcon(IconData icon) => switch (icon) {
    Icons.grid_view_rounded => today,
    Icons.sports_gymnastics_rounded ||
    Icons.accessibility_new ||
    Icons.accessibility_new_rounded => movement,
    Icons.insights_rounded => progress,
    Icons.person ||
    Icons.person_outline ||
    Icons.person_outline_rounded => profile,
    Icons.fitness_center || Icons.fitness_center_rounded => strength,
    Icons.directions_walk => walk,
    Icons.chair_alt || Icons.chair_alt_rounded => chair,
    Icons.favorite_outline || Icons.favorite_outline_rounded => heart,
    Icons.shield_outlined => shield,
    Icons.timer_outlined => timer,
    Icons.local_fire_department_outlined => streak,
    Icons.repeat_rounded => repeat,
    _ => null,
  };
}

class KinfitGlyphPainter extends CustomPainter {
  const KinfitGlyphPainter(this.glyph, this.color);

  final KinfitGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    switch (glyph) {
      case KinfitGlyph.today:
        for (final tile in [
          const Rect.fromLTWH(4, 4, 7, 7),
          const Rect.fromLTWH(14, 4, 6, 7),
          const Rect.fromLTWH(4, 14, 7, 6),
          const Rect.fromLTWH(14, 14, 6, 6),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(tile, const Radius.circular(1.5)),
            paint,
          );
        }
      case KinfitGlyph.movement:
        canvas.drawCircle(const Offset(12, 5), 2, paint);
        canvas.drawPath(
          Path()
            ..moveTo(4, 9)
            ..quadraticBezierTo(12, 14, 20, 9)
            ..moveTo(12, 11.5)
            ..lineTo(12, 15)
            ..lineTo(7, 21)
            ..moveTo(12, 15)
            ..lineTo(17, 21),
          paint,
        );
      case KinfitGlyph.progress:
        canvas.drawPath(
          Path()
            ..moveTo(4, 4)
            ..lineTo(4, 20)
            ..lineTo(21, 20)
            ..moveTo(8, 15)
            ..lineTo(12, 11)
            ..lineTo(15, 13)
            ..lineTo(20, 7),
          paint,
        );
        canvas.drawCircle(const Offset(20, 7), 1, Paint()..color = color);
      case KinfitGlyph.profile:
        canvas.drawCircle(const Offset(12, 8), 3.5, paint);
        canvas.drawPath(
          Path()
            ..moveTo(4.5, 20)
            ..lineTo(4.5, 18.5)
            ..cubicTo(4.5, 12.5, 19.5, 12.5, 19.5, 18.5)
            ..lineTo(19.5, 20),
          paint,
        );
      case KinfitGlyph.strength:
        for (final x in [5.0, 15.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, 6.5, 4, 11),
              const Radius.circular(1.25),
            ),
            paint,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(9, 12)
            ..lineTo(15, 12)
            ..moveTo(2.5, 10)
            ..lineTo(2.5, 14)
            ..moveTo(21.5, 10)
            ..lineTo(21.5, 14),
          paint,
        );
      case KinfitGlyph.walk:
        canvas.drawCircle(const Offset(13.5, 4.5), 2, paint);
        canvas.drawPath(
          Path()
            ..moveTo(6, 13)
            ..lineTo(9, 10)
            ..lineTo(13, 9)
            ..lineTo(16, 13)
            ..lineTo(19, 13)
            ..moveTo(13, 9)
            ..lineTo(11.5, 15)
            ..lineTo(15, 17)
            ..lineTo(16.5, 21)
            ..moveTo(11.5, 15)
            ..lineTo(8, 21),
          paint,
        );
      case KinfitGlyph.chair:
        canvas.drawPath(
          Path()
            ..moveTo(6, 20)
            ..lineTo(6, 4)
            ..quadraticBezierTo(6, 3, 7, 3)
            ..lineTo(9, 3)
            ..quadraticBezierTo(10, 3, 10, 4)
            ..lineTo(11, 12.5)
            ..lineTo(17, 12.5)
            ..quadraticBezierTo(19, 12.5, 19, 14.5)
            ..lineTo(19, 16)
            ..lineTo(6, 16)
            ..moveTo(17, 16)
            ..lineTo(18, 20),
          paint,
        );
      case KinfitGlyph.heart:
        canvas.drawPath(
          Path()
            ..moveTo(12, 20)
            ..cubicTo(9.5, 18, 3, 13.5, 3, 9)
            ..cubicTo(3, 4, 9.5, 2.5, 12, 7)
            ..cubicTo(14.5, 2.5, 21, 4, 21, 9)
            ..cubicTo(21, 13.5, 14.5, 18, 12, 20)
            ..close(),
          paint,
        );
      case KinfitGlyph.shield:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3)
            ..quadraticBezierTo(16.5, 5.5, 19.5, 6)
            ..lineTo(19.5, 11)
            ..quadraticBezierTo(19.5, 17.5, 12, 21)
            ..quadraticBezierTo(4.5, 17.5, 4.5, 11)
            ..lineTo(4.5, 6)
            ..quadraticBezierTo(7.5, 5.5, 12, 3)
            ..close()
            ..moveTo(8.5, 12)
            ..lineTo(11, 14.5)
            ..lineTo(15.5, 10),
          paint,
        );
      case KinfitGlyph.timer:
        canvas.drawCircle(const Offset(12, 13), 7.5, paint);
        canvas.drawPath(
          Path()
            ..moveTo(9, 2.5)
            ..lineTo(15, 2.5)
            ..moveTo(12, 2.5)
            ..lineTo(12, 5.5)
            ..moveTo(12, 9)
            ..lineTo(12, 13)
            ..lineTo(15, 14.5)
            ..moveTo(17.5, 7.5)
            ..lineTo(19.5, 5.5),
          paint,
        );
      case KinfitGlyph.streak:
        canvas.drawPath(
          Path()
            ..moveTo(13, 3)
            ..cubicTo(14, 8, 20, 9.5, 20, 14.5)
            ..cubicTo(20, 18.5, 16.5, 21, 12, 21)
            ..cubicTo(7.5, 21, 4, 18.5, 4, 14.5)
            ..quadraticBezierTo(4, 11, 7.5, 8.5)
            ..quadraticBezierTo(7.5, 11, 9.5, 12)
            ..quadraticBezierTo(9, 7, 13, 3)
            ..close()
            ..moveTo(12, 21)
            ..cubicTo(8, 19, 10, 16, 12.5, 14.5)
            ..cubicTo(15, 17, 15.5, 19.5, 12, 21),
          paint,
        );
      case KinfitGlyph.repeat:
        canvas.drawPath(
          Path()
            ..moveTo(4, 11)
            ..lineTo(4, 8.5)
            ..quadraticBezierTo(4, 6, 6.5, 6)
            ..lineTo(20, 6)
            ..moveTo(17, 3)
            ..lineTo(20, 6)
            ..lineTo(17, 9)
            ..moveTo(20, 13)
            ..lineTo(20, 15.5)
            ..quadraticBezierTo(20, 18, 17.5, 18)
            ..lineTo(4, 18)
            ..moveTo(7, 15)
            ..lineTo(4, 18)
            ..lineTo(7, 21),
          paint,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(KinfitGlyphPainter oldDelegate) =>
      glyph != oldDelegate.glyph || color != oldDelegate.color;
}

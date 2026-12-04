import 'dart:math' as math;

import 'package:flutter/material.dart';

enum KidSceneStyle { home, gameplay }

/// Bright playground-style backdrop drawn with shapes (no flat purple wash).
class KidSceneBackground extends StatelessWidget {
  final KidSceneStyle style;
  final Widget child;

  const KidSceneBackground({
    super.key,
    required this.style,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: style == KidSceneStyle.home
                  ? const [
                      Color(0xFF7DD3FC),
                      Color(0xFFA7F3D0),
                      Color(0xFFFDE68A),
                      Color(0xFFFDA4AF),
                    ]
                  : const [
                      Color(0xFF87CEEB),
                      Color(0xFFB2F5EA),
                      Color(0xFFC6F6D5),
                    ],
            ),
          ),
        ),
        CustomPaint(painter: _KidScenePainter(style: style)),
        child,
      ],
    );
  }
}

class _KidScenePainter extends CustomPainter {
  final KidSceneStyle style;

  _KidScenePainter({required this.style});

  @override
  void paint(Canvas canvas, Size size) {
    _paintClouds(canvas, size);
    _paintHills(canvas, size);
    if (style == KidSceneStyle.home) {
      _paintBalloons(canvas, size);
      _paintPinwheels(canvas, size);
      _paintBlocks(canvas, size);
    } else {
      _paintFloatingStars(canvas, size);
      _paintBubbles(canvas, size);
    }
  }

  void _paintClouds(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.88);
    void cloud(double x, double y, double scale) {
      canvas.drawCircle(Offset(x, y), 18 * scale, paint);
      canvas.drawCircle(Offset(x + 22 * scale, y - 6 * scale), 22 * scale, paint);
      canvas.drawCircle(Offset(x + 44 * scale, y), 16 * scale, paint);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + 22 * scale, y + 8 * scale), width: 70 * scale, height: 28 * scale),
        paint,
      );
    }

    cloud(size.width * 0.08, size.height * 0.08, 1.1);
    cloud(size.width * 0.55, size.height * 0.05, 0.9);
    cloud(size.width * 0.78, size.height * 0.14, 0.75);
    cloud(size.width * 0.22, size.height * 0.18, 0.65);
  }

  void _paintHills(Canvas canvas, Size size) {
    final back = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.68, size.width * 0.5, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.75, size.height * 0.88, size.width, size.height * 0.74)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(back, Paint()..color = const Color(0xFF86EFAC));

    final front = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.8, size.width * 0.55, size.height * 0.9)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.98, size.width, size.height * 0.86)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFF4ADE80));
  }

  void _paintBalloons(Canvas canvas, Size size) {
    final balloons = <(Offset, Color)>[
      (Offset(size.width * 0.12, size.height * 0.32), const Color(0xFFF472B6)),
      (Offset(size.width * 0.88, size.height * 0.28), const Color(0xFF60A5FA)),
      (Offset(size.width * 0.78, size.height * 0.4), const Color(0xFFFBBF24)),
    ];
    for (final (pos, color) in balloons) {
      final string = Paint()
        ..color = const Color(0xFF78716C)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas.drawLine(pos.translate(0, 18), pos.translate(0, 54), string);
      canvas.drawOval(Rect.fromCenter(center: pos, width: 28, height: 36), Paint()..color = color);
      canvas.drawCircle(pos.translate(-6, -8), 5, Paint()..color = Colors.white.withValues(alpha: 0.45));
    }
  }

  void _paintPinwheels(Canvas canvas, Size size) {
    void pinwheel(Offset center, Color a, Color b) {
      canvas.drawLine(
        center,
        center.translate(0, 36),
        Paint()
          ..color = const Color(0xFFA8A29E)
          ..strokeWidth = 3,
      );
      for (var i = 0; i < 4; i++) {
        final paint = Paint()..color = i.isEven ? a : b;
        final path = Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + 16, center.dy - 4)
          ..quadraticBezierTo(center.dx + 8, center.dy + 8, center.dx, center.dy);
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(i * math.pi / 2);
        canvas.translate(-center.dx, -center.dy);
        canvas.drawPath(path, paint);
        canvas.restore();
      }
      canvas.drawCircle(center, 4, Paint()..color = Colors.white);
    }

    pinwheel(Offset(size.width * 0.18, size.height * 0.72), const Color(0xFFFB7185), const Color(0xFFFDE047));
    pinwheel(Offset(size.width * 0.86, size.height * 0.7), const Color(0xFF38BDF8), const Color(0xFFA3E635));
  }

  void _paintBlocks(Canvas canvas, Size size) {
    final blocks = [
      (Rect.fromLTWH(size.width * 0.08, size.height * 0.86, 34, 34), const Color(0xFFF87171)),
      (Rect.fromLTWH(size.width * 0.14, size.height * 0.9, 28, 28), const Color(0xFF60A5FA)),
      (Rect.fromLTWH(size.width * 0.82, size.height * 0.88, 32, 32), const Color(0xFFFBBF24)),
    ];
    for (final (rect, color) in blocks) {
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), Paint()..color = color);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(5), const Radius.circular(4)),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _paintFloatingStars(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.85);
    void star(Offset center, double radius) {
      final path = Path();
      for (var i = 0; i < 5; i++) {
        final angle = -math.pi / 2 + i * 2 * math.pi / 5;
        final outer = Offset(center.dx + math.cos(angle) * radius, center.dy + math.sin(angle) * radius);
        final innerAngle = angle + math.pi / 5;
        final inner = Offset(
          center.dx + math.cos(innerAngle) * radius * 0.45,
          center.dy + math.sin(innerAngle) * radius * 0.45,
        );
        if (i == 0) {
          path.moveTo(outer.dx, outer.dy);
        } else {
          path.lineTo(outer.dx, outer.dy);
        }
        path.lineTo(inner.dx, inner.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    star(Offset(size.width * 0.12, size.height * 0.22), 10);
    star(Offset(size.width * 0.9, size.height * 0.26), 8);
    star(Offset(size.width * 0.72, size.height * 0.12), 7);
  }

  void _paintBubbles(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.35), 12, paint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.42), 9, paint);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.55), 7, paint);
  }

  @override
  bool shouldRepaint(covariant _KidScenePainter oldDelegate) => oldDelegate.style != style;
}

/// Big friendly teddy drawn with shapes — used as the home/splash hero.
class CuteTeddyMascot extends StatelessWidget {
  final double size;

  const CuteTeddyMascot({super.key, this.size = 180});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TeddyPainter()),
    );
  }
}

class _TeddyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2 + s * 0.02);
    final fur = Paint()..color = const Color(0xFFD2A679);
    final furDark = Paint()..color = const Color(0xFFB8885A);
    final muzzle = Paint()..color = const Color(0xFFF5E6D3);
    final blush = Paint()..color = const Color(0xFFFF8FAB).withValues(alpha: 0.55);
    final outline = Paint()
      ..color = const Color(0xFF7C4A2D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.025
      ..strokeJoin = StrokeJoin.round;

    // Soft glow plate behind teddy
    canvas.drawCircle(
      center.translate(0, s * 0.02),
      s * 0.48,
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      center.translate(0, s * 0.02),
      s * 0.42,
      Paint()..color = const Color(0xFFFFF7ED).withValues(alpha: 0.9),
    );

    // Ears
    final leftEar = Offset(center.dx - s * 0.28, center.dy - s * 0.28);
    final rightEar = Offset(center.dx + s * 0.28, center.dy - s * 0.28);
    canvas.drawCircle(leftEar, s * 0.14, fur);
    canvas.drawCircle(rightEar, s * 0.14, fur);
    canvas.drawCircle(leftEar, s * 0.14, outline);
    canvas.drawCircle(rightEar, s * 0.14, outline);
    canvas.drawCircle(leftEar, s * 0.07, Paint()..color = const Color(0xFFE8B4A0));
    canvas.drawCircle(rightEar, s * 0.07, Paint()..color = const Color(0xFFE8B4A0));

    // Head
    final headR = s * 0.3;
    canvas.drawCircle(center.translate(0, -s * 0.06), headR, fur);
    canvas.drawCircle(center.translate(0, -s * 0.06), headR, outline);

    // Body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center.translate(0, s * 0.28), width: s * 0.52, height: s * 0.42),
      Radius.circular(s * 0.22),
    );
    canvas.drawRRect(bodyRect, fur);
    canvas.drawRRect(bodyRect, outline);
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, s * 0.28), width: s * 0.3, height: s * 0.26),
      muzzle,
    );

    // Arms
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(-s * 0.3, s * 0.22), width: s * 0.16, height: s * 0.22),
      furDark,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(s * 0.3, s * 0.18), width: s * 0.16, height: s * 0.22),
      furDark,
    );

    // Face
    final face = center.translate(0, -s * 0.02);
    canvas.drawOval(
      Rect.fromCenter(center: face, width: s * 0.28, height: s * 0.22),
      muzzle,
    );
    canvas.drawCircle(face.translate(-s * 0.12, -s * 0.02), s * 0.055, blush);
    canvas.drawCircle(face.translate(s * 0.12, -s * 0.02), s * 0.055, blush);

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF3E2723);
    canvas.drawCircle(face.translate(-s * 0.08, -s * 0.06), s * 0.035, eyePaint);
    canvas.drawCircle(face.translate(s * 0.08, -s * 0.06), s * 0.035, eyePaint);
    canvas.drawCircle(face.translate(-s * 0.07, -s * 0.07), s * 0.012, Paint()..color = Colors.white);
    canvas.drawCircle(face.translate(s * 0.09, -s * 0.07), s * 0.012, Paint()..color = Colors.white);

    // Nose + smile
    canvas.drawOval(
      Rect.fromCenter(center: face.translate(0, s * 0.02), width: s * 0.07, height: s * 0.05),
      Paint()..color = const Color(0xFF5D4037),
    );
    final smile = Path()
      ..moveTo(face.dx - s * 0.05, face.dy + s * 0.06)
      ..quadraticBezierTo(face.dx, face.dy + s * 0.1, face.dx + s * 0.05, face.dy + s * 0.06);
    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF5D4037)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018
        ..strokeCap = StrokeCap.round,
    );

    // Scarf
    final scarf = Path()
      ..moveTo(center.dx - s * 0.2, center.dy + s * 0.1)
      ..quadraticBezierTo(center.dx, center.dy + s * 0.16, center.dx + s * 0.2, center.dy + s * 0.1)
      ..lineTo(center.dx + s * 0.18, center.dy + s * 0.2)
      ..quadraticBezierTo(center.dx, center.dy + s * 0.24, center.dx - s * 0.18, center.dy + s * 0.2)
      ..close();
    canvas.drawPath(scarf, Paint()..color = const Color(0xFFEF4444));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx + s * 0.02, center.dy + s * 0.16, s * 0.08, s * 0.18),
        Radius.circular(s * 0.02),
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Chocolate cake with three candles. Size ≈ 280 × 300.
class CakePainter extends CustomPainter {
  final bool lit;
  final double t; // 0..1 looping flame animation
  final double smoke; // 0..1 after blowing out, <0 = none
  CakePainter({required this.lit, required this.t, this.smoke = -1});

  @override
  void paint(Canvas c, Size s) {
    final w = s.width;

    // warm glow while candles are lit
    if (lit) {
      final glowRect = Rect.fromCircle(center: Offset(w / 2, 150), radius: 170);
      c.drawCircle(
        Offset(w / 2, 150),
        170,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xFFFFC857).o(.22 + .05 * math.sin(t * math.pi * 2)),
            Colors.transparent,
          ]).createShader(glowRect),
      );
    }

    // plate
    c.drawOval(Rect.fromLTWH(6, 252, w - 12, 34),
        Paint()..color = const Color(0xFFDDE3F7).o(.95));
    c.drawOval(Rect.fromLTWH(26, 250, w - 52, 26),
        Paint()..color = const Color(0xFFF4F6FF));

    // bottom layer
    final bottom = RRect.fromRectAndRadius(
        Rect.fromLTWH(28, 160, w - 56, 104), const Radius.circular(20));
    c.drawRRect(
      bottom,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8A4A2B), Color(0xFF4A2616)],
        ).createShader(bottom.outerRect),
    );
    // top layer
    final top = RRect.fromRectAndRadius(
        Rect.fromLTWH(58, 98, w - 116, 76), const Radius.circular(18));
    c.drawRRect(
      top,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9A5632), Color(0xFF59301B)],
        ).createShader(top.outerRect),
    );

    final frosting = Paint()..color = const Color(0xFFFFD6E3);
    // bottom frosting + drips
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(28, 150, w - 56, 28), const Radius.circular(14)),
        frosting);
    for (final dx in [44.0, 92.0, 150.0, 204.0]) {
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(dx, 168, 18, 30 + (dx % 3) * 8), const Radius.circular(9)),
          frosting);
    }
    // top frosting + drips
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(58, 88, w - 116, 24), const Radius.circular(12)),
        frosting);
    for (final dx in [w / 2 - 52, w / 2 + 6]) {
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(dx, 104, 16, 26), const Radius.circular(8)),
          frosting);
    }

    // sprinkles
    final sprinkle = [const Color(0xFFFFC857), const Color(0xFF4DD0E1), const Color(0xFFFF2D78)];
    for (var i = 0; i < 14; i++) {
      c.save();
      c.translate(40 + (i * 37) % (w - 80), 205 + (i * 13) % 40);
      c.rotate(i * 1.3);
      c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 8, 3), const Radius.circular(2)),
          Paint()..color = sprinkle[i % 3]);
      c.restore();
    }

    // candles + flames
    final candleColors = [const Color(0xFF6EC6FF), const Color(0xFFFFC857), const Color(0xFFB69CFF)];
    for (var i = 0; i < 3; i++) {
      final cx = w / 2 + (i - 1) * 38.0;
      final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 5, 50, 10, 46), const Radius.circular(3));
      c.drawRRect(rect, Paint()..color = candleColors[i]);
      c.drawRect(Rect.fromLTWH(cx - 5, 62, 10, 4), Paint()..color = Colors.white.o(.5));

      if (lit) {
        final f = 1 + .14 * math.sin(t * math.pi * 2 + i * 1.7);
        c.drawCircle(
          Offset(cx, 38),
          22,
          Paint()
            ..color = const Color(0xFFFFC857).o(.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
        final flame = Path()
          ..moveTo(cx, 50 - 28 * f)
          ..quadraticBezierTo(cx + 10, 40, cx, 50)
          ..quadraticBezierTo(cx - 10, 40, cx, 50 - 28 * f);
        c.drawPath(flame, Paint()..color = const Color(0xFFFF9F1C));
        final inner = Path()
          ..moveTo(cx, 50 - 14 * f)
          ..quadraticBezierTo(cx + 4, 45, cx, 50)
          ..quadraticBezierTo(cx - 4, 45, cx, 50 - 14 * f);
        c.drawPath(inner, Paint()..color = const Color(0xFFFFF3B0));
      } else {
        // wick
        c.drawLine(Offset(cx, 50), Offset(cx, 44),
            Paint()..color = Colors.black54..strokeWidth = 1.6);
        // smoke wisp
        if (smoke >= 0 && smoke < 1) {
          final path = Path()..moveTo(cx, 44);
          for (var k = 1; k <= 24; k++) {
            final yy = 44 - 70 * smoke * k / 24;
            path.lineTo(cx + math.sin(k * .5 + i) * 7 * smoke, yy);
          }
          c.drawPath(
              path,
              Paint()
                ..color = Colors.white.o(.55 * (1 - smoke))
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round
                ..strokeWidth = 2.4);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CakePainter old) =>
      old.lit != lit || old.t != t || old.smoke != smoke;
}

/// A glossy balloon, 70 × 100.
class BalloonPainter extends CustomPainter {
  final Color color;
  BalloonPainter(this.color);

  @override
  void paint(Canvas c, Size s) {
    final body = Rect.fromLTWH(0, 0, s.width, s.height * .84);
    c.drawOval(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.4),
          radius: .95,
          colors: [Color.lerp(color, Colors.white, .55)!, color, Color.lerp(color, Colors.black, .35)!],
          stops: const [0, .55, 1],
        ).createShader(body),
    );
    // shine
    c.drawOval(Rect.fromLTWH(s.width * .2, s.height * .1, s.width * .16, s.height * .2),
        Paint()..color = Colors.white.o(.55));
    // knot
    final knot = Path()
      ..moveTo(s.width / 2, s.height * .84)
      ..lineTo(s.width / 2 - 5, s.height * .9)
      ..lineTo(s.width / 2 + 5, s.height * .9)
      ..close();
    c.drawPath(knot, Paint()..color = color);
    // string
    final string = Path()
      ..moveTo(s.width / 2, s.height * .9)
      ..quadraticBezierTo(s.width / 2 + 8, s.height * .95, s.width / 2, s.height);
    c.drawPath(
        string,
        Paint()
          ..color = Colors.white.o(.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(covariant BalloonPainter old) => old.color != color;
}

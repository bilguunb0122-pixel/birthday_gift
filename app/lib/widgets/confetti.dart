import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';

const _colors = [
  Color(0xFFFF2D78),
  Color(0xFFFFC857),
  Color(0xFF4DD0E1),
  Color(0xFF9B7BFF),
  Color(0xFF6EE7A8),
  Color(0xFFFF8A5B),
  Colors.white,
];

class _Particle {
  final double x0, drift, speed, phase, size, spin, vx, vy;
  final Color color;
  final bool round;

  _Particle(math.Random r)
      : x0 = r.nextDouble(),
        drift = 10 + r.nextDouble() * 30,
        speed = 80 + r.nextDouble() * 140,
        phase = r.nextDouble() * 6.28,
        size = 6 + r.nextDouble() * 7,
        spin = 2 + r.nextDouble() * 6,
        vx = (r.nextDouble() - .5) * 700,
        vy = -(500 + r.nextDouble() * 800),
        color = _colors[r.nextInt(_colors.length)],
        round = r.nextBool();
}

/// [rain] = endless falling confetti. Otherwise a one-shot burst from the bottom.
class ConfettiLayer extends StatefulWidget {
  final bool rain;
  final int count;
  const ConfettiLayer({super.key, this.rain = false, this.count = 90});

  @override
  State<ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<ConfettiLayer> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final List<_Particle> _ps;
  double _t = 0;

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    _ps = List.generate(widget.count, (_) => _Particle(r));
    _ticker = createTicker((d) {
      if (!widget.rain && d.inMilliseconds > 4200) {
        _ticker.stop();
      }
      setState(() => _t = d.inMicroseconds / 1e6);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(painter: _ConfettiPainter(_ps, _t, widget.rain)),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> ps;
  final double t;
  final bool rain;
  _ConfettiPainter(this.ps, this.t, this.rain);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in ps) {
      double x, y, op = 1;
      if (rain) {
        final h = size.height + 40;
        y = ((p.phase * 100 + p.speed * t) % h) - 20;
        x = p.x0 * size.width + math.sin(t * 1.5 + p.phase) * p.drift;
      } else {
        const g = 900.0;
        x = size.width / 2 + p.vx * t * .8;
        y = size.height * .75 + p.vy * t * .9 + .5 * g * t * t;
        op = (1 - (t - 2.2) / 1.6).clamp(0.0, 1.0).toDouble();
        if (op <= 0 || y > size.height + 30) continue;
      }
      paint.color = p.color.o(op);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * p.spin + p.phase);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * .55), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => true;
}

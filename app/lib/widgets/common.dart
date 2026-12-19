import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Pill-shaped gradient button.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool gold;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.gold = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gold
        ? [Palette.gold, const Color(0xFFFF9F43)]
        : [Palette.pink, Palette.rose];
    return Opacity(
      opacity: onPressed == null ? .5 : 1,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(color: colors.first.o(.45), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: loading ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 16),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text(label,
                      style: sans(16, gold ? Palette.ink : Colors.white, w: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted-glass card used on the dark screens.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.o(.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.o(.18)),
        boxShadow: [BoxShadow(color: Colors.black.o(.25), blurRadius: 30, offset: const Offset(0, 12))],
      ),
      child: child,
    );
  }
}

/// Fades + slides its child in after [delayMs].
class Reveal extends StatefulWidget {
  final int delayMs;
  final Widget child;
  final double dy;
  const Reveal({super.key, this.delayMs = 0, this.dy = 24, required this.child});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curved,
      builder: (_, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(offset: Offset(0, (1 - curved.value) * widget.dy), child: child),
      ),
      child: widget.child,
    );
  }
}

/// Soft twinkling stars for the dark night-sky screens.
class Starfield extends StatefulWidget {
  const Starfield({super.key});
  @override
  State<Starfield> createState() => _StarfieldState();
}

class _StarfieldState extends State<Starfield> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  final List<List<double>> _stars = List.generate(
      40, (i) => [((i * 97) % 100) / 100, ((i * 53 + 17) % 100) / 100, (i % 5) / 5 * 6.28]);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _StarPainter(_stars, _c.value)),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final List<List<double>> stars;
  final double t;
  _StarPainter(this.stars, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in stars) {
      final tw = 0.35 + 0.65 * ((1 + _sin(t * 6.28 + s[2])) / 2);
      canvas.drawCircle(Offset(s[0] * size.width, s[1] * size.height), 1.1 + tw,
          Paint()..color = Colors.white.o(.5 * tw));
    }
  }

  double _sin(double x) => math.sin(x);

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.t != t;
}


/// Soft hearts that drift upward forever. Cheap, looped, and seamless.
class FloatingHearts extends StatefulWidget {
  final Color color;
  final int count;
  final double opacity;
  const FloatingHearts({super.key, required this.color, this.count = 14, this.opacity = .22});

  @override
  State<FloatingHearts> createState() => _FloatingHeartsState();
}

class _FloatingHeartsState extends State<FloatingHearts> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

  // [x0, phase, size, speed(int), sway]
  late final List<List<double>> _h = List.generate(widget.count, (i) {
    final r = math.Random(i * 7 + 3);
    return [r.nextDouble(), r.nextDouble(), 10 + r.nextDouble() * 22, (1 + i % 3).toDouble(), r.nextDouble() * 6.28];
  });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) =>
              CustomPaint(painter: _HeartsPainter(_h, _c.value, widget.color, widget.opacity)),
        ),
      ),
    );
  }
}

class _HeartsPainter extends CustomPainter {
  final List<List<double>> hs;
  final double t;
  final Color color;
  final double opacity;
  _HeartsPainter(this.hs, this.t, this.color, this.opacity);

  Path _heart(double s) {
    final p = Path()
      ..moveTo(0, s * .3)
      ..cubicTo(-s, -s * .4, -s * .5, -s, 0, -s * .45)
      ..cubicTo(s * .5, -s, s, -s * .4, 0, s * .3)
      ..close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final h in hs) {
      final prog = (h[1] + t * h[3]) % 1.0;
      final y = size.height * (1.1 - prog * 1.2);
      final x = h[0] * size.width + math.sin(t * h[3] * 2 * math.pi + h[4]) * 18;
      paint.color = color.o(opacity * math.sin(prog * math.pi));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(t * h[3] * 2 * math.pi + h[4]) * .25);
      canvas.drawPath(_heart(h[2]), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _HeartsPainter old) => old.t != t || old.color != color;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../sfx.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/painters.dart';

/// 5. Бөмбөлгүүдийг хагал to reveal reasons.
class BalloonStep extends StatefulWidget {
  final List<String> reasons;
  final VoidCallback onNext;
  const BalloonStep({super.key, required this.reasons, required this.onNext});

  @override
  State<BalloonStep> createState() => _BalloonStepState();
}

class _BalloonStepState extends State<BalloonStep> with SingleTickerProviderStateMixin {
  static const _colors = [
    Color(0xFF4DA3FF),
    Color(0xFFFFD23F),
    Color(0xFFFF4D8D),
    Color(0xFF6EE7A8),
    Color(0xFFB07CFF),
    Color(0xFFFF8A5B),
  ];
  static const _spots = [
    Offset(.06, .00),
    Offset(.62, .04),
    Offset(.86, .36),
    Offset(.34, .34),
    Offset(.04, .68),
    Offset(.60, .70),
  ];

  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  late final List<String> _reasons = widget.reasons.take(6).toList();
  late final List<bool> _popped = List.filled(_reasons.length, false);
  int? _shown;
  int _count = 0;
  final List<_BurstInfo> _bursts = [];
  int _burstId = 0;

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  void _pop(int i, Offset center) {
    HapticFeedback.mediumImpact();
    sfx('pop.wav');
    final id = _burstId++;
    setState(() {
      _popped[i] = true;
      _shown = i;
      _count++;
      _bursts.add(_BurstInfo(id, center, _colors[i % _colors.length]));
    });
  }

  @override
  Widget build(BuildContext context) {
    final left = _reasons.length - _count;
    final done = left == 0;
    return Stack(
      children: [
        const Positioned.fill(child: Starfield()),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
          child: Column(
            children: [
              Text('Бөмбөлгүүдийг хагал 🎈', style: serif(28, Colors.white)),
              const SizedBox(height: 6),
              Text(
                done
                    ? 'Энэ бүгд шалтгаан. (Үнэндээ үүнээс хавьгүй олон.)'
                    : '$left шалтгаан дотор нь хүлээж байна. Нэг нэгээр нь хагал.',
                textAlign: TextAlign.center,
                style: sans(13, Colors.white70),
              ),
              Expanded(
                child: LayoutBuilder(builder: (context, cs) {
                  return Stack(
                    children: [
                      for (var i = 0; i < _reasons.length; i++)
                        if (!_popped[i])
                          Positioned(
                            left: _spots[i].dx * (cs.maxWidth - 70),
                            top: _spots[i].dy * (cs.maxHeight - 110),
                            child: AnimatedBuilder(
                              animation: _float,
                              builder: (_, child) => Transform.translate(
                                offset: Offset(0, math.sin(_float.value * math.pi * 2 + i) * 9),
                                child: child,
                              ),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _pop(
                                  i,
                                  Offset(
                                    _spots[i].dx * (cs.maxWidth - 70) + 35,
                                    _spots[i].dy * (cs.maxHeight - 110) + 42,
                                  ),
                                ),
                                child: SizedBox(
                                  width: 70,
                                  height: 100,
                                  child: CustomPaint(painter: BalloonPainter(_colors[i % _colors.length])),
                                ),
                              ),
                            ),
                          ),
                      for (final b in _bursts)
                        Positioned(
                          key: ValueKey('burst-${b.id}'),
                          left: b.center.dx - 90,
                          top: b.center.dy - 90,
                          child: IgnorePointer(
                            child: PopBurst(
                              color: b.color,
                              onDone: () {
                                if (mounted) setState(() => _bursts.removeWhere((x) => x.id == b.id));
                              },
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ),
              SizedBox(
                height: 132,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: Tween(begin: .92, end: 1.0).animate(a), child: c),
                  ),
                  child: _shown == null
                      ? const SizedBox.shrink(key: ValueKey('none'))
                      : GlassCard(
                          key: ValueKey(_shown),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ШАЛТГААН №${_shown! + 1}',
                                  style: sans(11, Palette.gold, w: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Text(_reasons[_shown!], style: sans(15, Colors.white, h: 1.4)),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: done ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !done,
                  child: PrimaryButton(label: 'Үргэлжлүүл  →', onPressed: widget.onNext),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BurstInfo {
  final int id;
  final Offset center;
  final Color color;
  _BurstInfo(this.id, this.center, this.color);
}

/// Little ring + confetti sparks when a balloon pops.
class PopBurst extends StatefulWidget {
  final Color color;
  final VoidCallback onDone;
  const PopBurst({super.key, required this.color, required this.onDone});

  @override
  State<PopBurst> createState() => _PopBurstState();
}

class _PopBurstState extends State<PopBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _BurstPainter(widget.color, _c.value)),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final Color color;
  final double t;
  _BurstPainter(this.color, this.t);

  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width / 2, s.height / 2);
    final e = Curves.easeOutCubic.transform(t);
    c.drawCircle(
      center,
      12 + 60 * e,
      Paint()
        ..color = color.o(.6 * (1 - t))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - t) + .5,
    );
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi * 2 / 14 + (i.isEven ? .1 : -.1);
      final r = 18 + (i.isEven ? 66 : 46) * e;
      c.drawCircle(
        center + Offset(math.cos(a), math.sin(a)) * r,
        (i.isEven ? 5.0 : 3.2) * (1 - t) + .4,
        Paint()..color = (i % 3 == 0 ? Colors.white : color).o(1 - t),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}

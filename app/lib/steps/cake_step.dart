import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../sfx.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import '../widgets/painters.dart';

/// 4. Light the candles, make a wish, blow them out.
class CakeStep extends StatefulWidget {
  final VoidCallback onNext;
  const CakeStep({super.key, required this.onNext});

  @override
  State<CakeStep> createState() => _CakeStepState();
}

class _CakeStepState extends State<CakeStep> with TickerProviderStateMixin {
  late final AnimationController _flame =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  late final AnimationController _smoke =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  int _phase = 0; // 0 unlit, 1 lit, 2 blown out

  @override
  void dispose() {
    _flame.dispose();
    _smoke.dispose();
    super.dispose();
  }

  void _tap() {
    if (_phase >= 2) return;
    HapticFeedback.mediumImpact();
    setState(() => _phase++);
    if (_phase == 2) {
      sfx('blow.wav');
      _smoke.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = switch (_phase) {
      0 => 'Лаагаа асаахын тулд хаана ч дар 🕯️',
      1 => 'Хүслээ шивнээд… дараад үлээ ✨',
      _ => '',
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: Stack(
        children: [
          const Positioned.fill(child: Starfield()),
          if (_phase == 2) const ConfettiLayer(key: ValueKey('cake-confetti')),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Эхлээд бялуу. Мэдээж. 🎂', style: serif(28, Colors.white)),
                const SizedBox(height: 28),
                SizedBox(
                  width: 280,
                  height: 300,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_flame, _smoke]),
                    builder: (_, __) => CustomPaint(
                      painter: CakePainter(
                        lit: _phase == 1,
                        t: _flame.value,
                        smoke: _phase == 2 ? _smoke.value : -1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: _phase < 2
                      ? Text(hint, key: ValueKey(_phase), style: sans(14, Colors.white70))
                      : PrimaryButton(
                          key: const ValueKey('next'), label: 'Үргэлжлүүл  →', onPressed: widget.onNext),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

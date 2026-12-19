import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';

/// 8. Finale – confetti rain, teddy bear, “made with love”.
class FinalStep extends StatefulWidget {
  final String name;
  final String sender;
  final VoidCallback onReplay;
  final VoidCallback onClose;
  const FinalStep({
    super.key,
    required this.name,
    required this.sender,
    required this.onReplay,
    required this.onClose,
  });

  @override
  State<FinalStep> createState() => _FinalStepState();
}

class _FinalStepState extends State<FinalStep> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  final List<int> _bursts = [0];
  int _nextBurst = 1;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      if (!mounted) return;
      setState(() {
        _bursts.add(_nextBurst++);
        if (_bursts.length > 2) _bursts.removeAt(0);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: Starfield()),
        const ConfettiLayer(rain: true, count: 70),
        for (final id in _bursts) ConfettiLayer(key: ValueKey('fw-$id'), count: 60),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Reveal(
                child: Text('ТӨРСӨН ӨДРИЙН\nМЭНД ХҮРГЭЕ',
                    textAlign: TextAlign.center,
                    style: serif(34, Palette.cream, h: 1.1).copyWith(letterSpacing: 2)),
              ),
              Reveal(
                delayMs: 300,
                child: Text('${widget.name}!', style: script(52, Palette.gold, w: FontWeight.w700)),
              ),
              const SizedBox(height: 16),
              AnimatedBuilder(
                animation: _c,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, math.sin(_c.value * math.pi * 2) * 10),
                  child: child,
                ),
                child: Container(
                  width: 190,
                  height: 190,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [Palette.gold.o(.28), Colors.transparent]),
                  ),
                  child: const Text('🧸', style: TextStyle(fontSize: 120)),
                ),
              ),
              const SizedBox(height: 12),
              Reveal(
                delayMs: 600,
                child: Text('Зөвхөн чамд зориулан, хайраар хийв —\n${widget.sender} ❤️',
                    textAlign: TextAlign.center, style: sans(15, Colors.white70, h: 1.5)),
              ),
              const SizedBox(height: 32),
              Reveal(
                delayMs: 900,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: widget.onReplay,
                      child: Text('↻  Дахин үзэх', style: sans(15, Colors.white70)),
                    ),
                    const SizedBox(width: 8),
                    PrimaryButton(label: 'Баярлалаа 💌', gold: true, onPressed: widget.onClose),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

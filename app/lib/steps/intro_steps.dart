import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';

/// 1. Pulsing heart.
class IntroStep extends StatefulWidget {
  final VoidCallback onNext;
  const IntroStep({super.key, required this.onNext});

  @override
  State<IntroStep> createState() => _IntroStepState();
}

class _IntroStepState extends State<IntroStep> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Reveal(
            child: Text('Төрсөн өдрийн\nсюрприз эндээс эхэлнэ',
                textAlign: TextAlign.center, style: serif(26, Palette.pink, h: 1.3)),
          ),
          const SizedBox(height: 56),
          GestureDetector(
            onTap: widget.onNext,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final s = 1 + .12 * Curves.easeInOut.transform(_c.value);
                return Transform.scale(
                  scale: s,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Palette.pink.o(.45), blurRadius: 70, spreadRadius: 12),
                      ],
                    ),
                    child: const Icon(Icons.favorite, size: 132, color: Palette.pink),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 56),
          Reveal(
            delayMs: 900,
            child: Text('зүрх дээр дарна уу', style: sans(14, Palette.ink.o(.55), w: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

/// 2. “It’s your birthday! Yay!!!” – auto-advances.
class YayStep extends StatefulWidget {
  final VoidCallback onNext;
  const YayStep({super.key, required this.onNext});

  @override
  State<YayStep> createState() => _YayStepState();
}

class _YayStepState extends State<YayStep> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2800), widget.onNext);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _t?.cancel();
        widget.onNext();
      },
      child: Stack(
        children: [
          const ConfettiLayer(count: 110),
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Text("Төрсөн өдрийн мэнд!\nЙаа!!! 🎉",
                  textAlign: TextAlign.center, style: serif(40, Colors.white, h: 1.25)),
            ),
          ),
        ],
      ),
    );
  }
}

/// 3. “Happy Birthday, Alex”
class NameStep extends StatelessWidget {
  final String name;
  final int? age;
  final VoidCallback onNext;
  const NameStep({super.key, required this.name, this.age, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: Text("өнөөдөр бол чиний өдөр", style: sans(15, Palette.ink.o(.6))),
          ),
          const SizedBox(height: 8),
          Reveal(
            delayMs: 250,
            child: Text('Төрсөн өдрийн\nмэнд хүргэе,', style: serif(36, Palette.ink, h: 1.15)),
          ),
          Reveal(
            delayMs: 550,
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                colors: [Palette.pink, Color(0xFFFF9F43)],
              ).createShader(r),
              child: Text(name, style: serif(52, Colors.white, h: 1.1)),
            ),
          ),
          const SizedBox(height: 12),
          Reveal(
            delayMs: 900,
            child: Text(
              age == null ? 'жил ирэх тусам улам гайхалтай болж байна ✨' : 'чи одоо $age нас хүрчихлээ ✨',
              style: sans(15, Palette.ink.o(.65)),
            ),
          ),
          const SizedBox(height: 48),
          Reveal(
            delayMs: 1300,
            child: PrimaryButton(label: "Явцгаая  →", onPressed: onNext),
          ),
        ],
      ),
    );
  }
}

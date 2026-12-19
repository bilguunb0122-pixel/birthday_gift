import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

import '../api.dart';
import '../steps/balloon_step.dart';
import '../steps/cake_step.dart';
import '../steps/final_step.dart';
import '../steps/intro_steps.dart';
import '../steps/memory_steps.dart';
import '../theme.dart';
import '../widgets/common.dart';

class _StepDef {
  final List<Color> bg; // always 2 colours so gradients can animate
  final bool lightBg;
  final Widget Function() build;
  const _StepDef(this.bg, this.lightBg, this.build);
}

/// Plays the whole surprise, one full-screen step at a time.
class PlayerScreen extends StatefulWidget {
  final Gift gift;
  const PlayerScreen({super.key, required this.gift});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  static const _light = [Palette.blush, Color(0xFFFFE3EC)];
  static const _pink = [Color(0xFFFF2D78), Color(0xFFFF6B9D)];
  static const _night = [Palette.navy, Palette.navy2];

  late final List<_StepDef> _steps;
  int _i = 0;
  final AudioPlayer _music = AudioPlayer();

  @override
  void dispose() {
    _music.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.lightImpact();
    if (_i < _steps.length - 1) setState(() => _i++);
  }

  @override
  void initState() {
    super.initState();
    final g = widget.gift;
    _music.setReleaseMode(ReleaseMode.loop);
    _music.play(AssetSource('song.wav'), volume: 0.7);
    _steps = [
      _StepDef(_light, true, () => IntroStep(onNext: _next)),
      _StepDef(_pink, false, () => YayStep(onNext: _next)),
      _StepDef(_light, true, () => NameStep(name: g.recipientName, age: g.age, onNext: _next)),
      _StepDef(_night, false, () => CakeStep(onNext: _next)),
      if (g.reasons.isNotEmpty)
        _StepDef(_night, false, () => BalloonStep(reasons: g.reasons, onNext: _next)),
      if (g.photos.isNotEmpty)
        _StepDef(_night, false, () => PhotoStep(photos: g.photos, onNext: _next)),
      if (g.letter.trim().isNotEmpty)
        _StepDef(_night, false,
            () => LetterStep(name: g.recipientName, letter: g.letter.trim(), onNext: _next)),
      _StepDef(
        const [Color(0xFF14123A), Color(0xFF2A1A66)],
        false,
        () => FinalStep(
          name: g.recipientName,
          sender: g.senderName,
          onReplay: () => setState(() => _i = 0),
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = _steps[_i];
    final fg = s.lightBg ? Palette.ink : Colors.white;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: s.lightBg ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: s.bg,
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: FloatingHearts(
                    color: s.lightBg ? Palette.pink : (_i == 1 ? Colors.white : Palette.rose),
                    opacity: s.lightBg ? .18 : .12,
                  ),
                ),
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 650),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, .05), end: Offset.zero)
                            .animate(anim),
                        child: ScaleTransition(
                          scale: Tween<double>(begin: .96, end: 1).animate(anim),
                          child: child,
                        ),
                      ),
                    ),
                    child: KeyedSubtree(key: ValueKey(_i), child: s.build()),
                  ),
                ),
                // progress bar + close
                Positioned(
                  top: 8,
                  left: 16,
                  right: 8,
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_i + 1) / _steps.length,
                            minHeight: 4,
                            backgroundColor: fg.o(.15),
                            valueColor: const AlwaysStoppedAnimation(Palette.pink),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: fg.o(.7)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

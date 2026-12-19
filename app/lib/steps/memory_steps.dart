import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';

/// 6. Polaroid carousel.
class PhotoStep extends StatefulWidget {
  final List<String> photos;
  final VoidCallback onNext;
  const PhotoStep({super.key, required this.photos, required this.onNext});

  @override
  State<PhotoStep> createState() => _PhotoStepState();
}

class _PhotoStepState extends State<PhotoStep> {
  final _pc = PageController(viewportFraction: .78);
  int _page = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: Starfield()),
        Padding(
          padding: const EdgeInsets.only(top: 56, bottom: 24),
          child: Column(
            children: [
              Text('Санаж байна уу? 📸', style: serif(28, Colors.white)),
              const SizedBox(height: 6),
              Text('шудраад үзээрэй  ➜', style: sans(13, Colors.white60)),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: widget.photos.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => AnimatedScale(
                    duration: const Duration(milliseconds: 300),
                    scale: i == _page ? 1 : .9,
                    child: Transform.rotate(
                      angle: i.isEven ? -.03 : .03,
                      child: _Polaroid(url: widget.photos[i]),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.photos.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _page ? Palette.gold : Colors.white30,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Үргэлжлүүл  ✨', onPressed: widget.onNext),
            ],
          ),
        ),
      ],
    );
  }
}

class _Polaroid extends StatelessWidget {
  final String url;
  const _Polaroid({required this.url});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 28),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 44),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [BoxShadow(color: Colors.black.o(.4), blurRadius: 28, offset: const Offset(0, 14))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox.expand(
          child: Image.network(
            url,
            fit: BoxFit.cover,
            loadingBuilder: (_, child, p) => p == null
                ? child
                : const Center(child: CircularProgressIndicator(color: Palette.pink)),
            errorBuilder: (_, __, ___) => Container(
              color: Colors.black12,
              child: const Icon(Icons.broken_image_outlined, size: 48, color: Colors.black38),
            ),
          ),
        ),
      ),
    );
  }
}

/// 7. Handwritten letter with typewriter effect.
class LetterStep extends StatefulWidget {
  final String name;
  final String letter;
  final VoidCallback onNext;
  const LetterStep({super.key, required this.name, required this.letter, required this.onNext});

  @override
  State<LetterStep> createState() => _LetterStepState();
}

class _LetterStepState extends State<LetterStep> {
  Timer? _t;
  int _n = 0;

  bool get _done => _n >= widget.letter.length;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 32), (t) {
      if (_done) {
        t.cancel();
        return;
      }
      setState(() => _n++);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: Starfield()),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
          child: Column(
            children: [
              Text('Бяцхан захидал ✉️', style: serif(28, Colors.white)),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: GestureDetector(
                      onTap: () => setState(() => _n = widget.letter.length),
                      child: Transform.rotate(
                        angle: -.02,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(26),
                          decoration: BoxDecoration(
                            color: Palette.cream,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.o(.4), blurRadius: 30, offset: const Offset(0, 16)),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Хайрт ${widget.name},',
                                  style: script(30, const Color(0xFF7A4A1E), w: FontWeight.w700)),
                              const SizedBox(height: 12),
                              Text(widget.letter.substring(0, _n.clamp(0, widget.letter.length)),
                                  style: script(23, const Color(0xFF4A3A2A), h: 1.35)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: _done ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !_done,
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

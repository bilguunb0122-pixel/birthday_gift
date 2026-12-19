import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'create_screen.dart';
import 'player_screen.dart';

InputDecoration glassField(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: sans(14, Colors.white60),
      hintStyle: sans(14, Colors.white38),
      filled: true,
      fillColor: Colors.white.o(.08),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Palette.rose, width: 1.5),
      ),
      counterStyle: sans(11, Colors.white38),
    );

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _play(Gift g) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(gift: g)));
  }

  Future<void> _open() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final g = await GiftApi.fetch(code);
      if (!mounted) return;
      _play(g);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Серверт холбогдож чадсангүй. Backend ажиллаж байна уу?');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Palette.navy, Palette.plum],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: Starfield()),
            const Positioned.fill(child: FloatingHearts(color: Palette.rose, opacity: .16)),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Reveal(
                        child: Container(
                          width: 120,
                          height: 120,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [Palette.pink.o(.5), Colors.transparent]),
                          ),
                          child: const Text('🎁', style: TextStyle(fontSize: 64)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Reveal(
                        delayMs: 150,
                        child: Text('Төрсөн өдрийн бэлэг', style: serif(38, Colors.white)),
                      ),
                      const SizedBox(height: 6),
                      Reveal(
                        delayMs: 300,
                        child: Text('Дахин дахин нээж үзэх гайхамшиг 💖',
                            textAlign: TextAlign.center, style: sans(14, Colors.white70)),
                      ),
                      const SizedBox(height: 32),
                      Reveal(
                        delayMs: 450,
                        child: GlassCard(
                          child: Column(
                            children: [
                              TextField(
                                controller: _code,
                                style: sans(16, Colors.white),
                                textInputAction: TextInputAction.go,
                                onSubmitted: (_) => _open(),
                                autocorrect: false,
                                decoration: glassField('Бэлгийн код', hint: 'жишээ: k3x9a2m'),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 10),
                                Text(_error!, style: sans(13, const Color(0xFFFF8A9B))),
                              ],
                              const SizedBox(height: 16),
                              PrimaryButton(label: 'Бэлэг нээх', loading: _loading, onPressed: _open),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Reveal(
                        delayMs: 600,
                        child: Column(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => const CreateScreen())),
                              icon: const Icon(Icons.add_rounded, color: Colors.white),
                              label: Text('Бэлэг үүсгэх', style: sans(15, Colors.white)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.white.o(.35)),
                                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                                shape: const StadiumBorder(),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _play(Gift.demo),
                              child: Text('▶  Жишээ үзэх', style: sans(14, Palette.gold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

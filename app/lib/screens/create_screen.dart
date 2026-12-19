import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart' show glassField;
import 'player_screen.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  static const _maxReasons = 6;
  static const _maxPhotos = 6;

  final _recipient = TextEditingController();
  final _sender = TextEditingController();
  final _age = TextEditingController();
  final _letter = TextEditingController();
  final List<TextEditingController> _reasons = List.generate(3, (_) => TextEditingController());
  final List<XFile> _photos = [];
  final List<Uint8List> _previews = [];

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_recipient, _sender, _age, _letter, ..._reasons]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 85, maxWidth: 1600);
    for (final f in picked) {
      if (_photos.length >= _maxPhotos) break;
      _photos.add(f);
      _previews.add(await f.readAsBytes());
    }
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    if (_recipient.text.trim().isEmpty || _sender.text.trim().isEmpty) {
      setState(() => _error = 'Хоёр нэрийг заавал бөглөнө үү.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final gift = await GiftApi.create(
        recipient: _recipient.text.trim(),
        sender: _sender.text.trim(),
        age: int.tryParse(_age.text.trim()),
        letter: _letter.text.trim(),
        reasons: _reasons.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList(),
        photos: _photos,
      );
      if (!mounted) return;
      await _showShareDialog(gift);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Сервертэй холбогдож чадсангүй. Backend ажиллаж байна уу?');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showShareDialog(Gift gift) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Palette.navy2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Бэлэг бэлэн боллоо 🎉', style: serif(24, Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Энэ кодыг илгээнэ үү — ${gift.recipientName}:', style: sans(14, Colors.white70)),
            const SizedBox(height: 14),
            SelectableText(gift.slug, style: sans(32, Palette.gold, w: FontWeight.w700)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(
                  text: '🎁 Таны төрсөн өдрийн бэлэг бэлэн боллоо! Бэлгийн аппыг нээгээд энэ кодыг оруулна уу: ${gift.slug}'));
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Хуулагдлаа')));
            },
            child: const Text('Хуулах'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => PlayerScreen(gift: gift)));
            },
            child: const Text('Урьдчилан харах'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Болсон'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Palette.navy, Palette.plum],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Row(children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Text('Бэлэг бэлдэх', style: serif(26, Colors.white)),
              ]),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(children: [
                  _field(_recipient, 'Хэнд зориулах вэ?', hint: 'Алтанзул', maxLength: 60),
                  _field(_sender, 'Хэнээс', hint: 'Чамд хайртай хүн', maxLength: 60),
                  _field(_age, 'Хэдэн нас хүрч байна (заавал биш)',
                      keyboard: TextInputType.number, maxLength: 3),
                ]),
              ),
              const SizedBox(height: 16),
              _section('Чамайг хайрлах шалтгаанууд 🎈', 'Тус бүр бөмбөлөг дотор нуугдана.'),
              GlassCard(
                child: Column(children: [
                  for (var i = 0; i < _reasons.length; i++)
                    _field(_reasons[i], 'Шалтгаан ${i + 1}', maxLength: 140, maxLines: 2),
                  if (_reasons.length < _maxReasons)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () =>
                            setState(() => _reasons.add(TextEditingController())),
                        icon: const Icon(Icons.add, color: Palette.gold),
                        label: Text('Дахин нэмэх', style: sans(14, Palette.gold)),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 16),
              _section('Зургууд 📸', 'Хамгийн ихдээ $_maxPhotos дурсамж.'),
              GlassCard(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < _previews.length; i++)
                      Stack(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(_previews[i], width: 84, height: 84, fit: BoxFit.cover),
                        ),
                        Positioned(
                          right: 2,
                          top: 2,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _photos.removeAt(i);
                              _previews.removeAt(i);
                            }),
                            child: const CircleAvatar(
                              radius: 11,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ]),
                    if (_photos.length < _maxPhotos)
                      InkWell(
                        onTap: _pickPhotos,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white38),
                          ),
                          child: const Icon(Icons.add_photo_alternate_outlined, color: Colors.white70),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _section('Таны захидал ✉️', 'Заавал биш, гэхдээ хамгийн олон дахин уншигддаг хэсэг.'),
              GlassCard(child: _field(_letter, 'Зүрх сэтгэлээсээ бичээрэй…', maxLines: 8, maxLength: 1500)),
              const SizedBox(height: 20),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_error!,
                      textAlign: TextAlign.center, style: sans(13, const Color(0xFFFF8A9B))),
                ),
              Center(child: PrimaryButton(label: 'Бэлэг үүсгэх 🎁', loading: _saving, onPressed: _submit)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, String sub) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: sans(17, Colors.white, w: FontWeight.w600)),
          Text(sub, style: sans(12, Colors.white60)),
        ]),
      );

  Widget _field(TextEditingController c, String label,
      {String? hint, int maxLines = 1, int? maxLength, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboard ?? (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
        style: sans(15, Colors.white),
        decoration: glassField(label, hint: hint),
      ),
    );
  }
}

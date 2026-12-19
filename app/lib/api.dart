import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class Gift {
  final String slug;
  final String recipientName;
  final String senderName;
  final int? age;
  final String letter;
  final List<String> reasons;
  final List<String> photos;

  const Gift({
    required this.slug,
    required this.recipientName,
    required this.senderName,
    this.age,
    this.letter = '',
    this.reasons = const [],
    this.photos = const [],
  });

  factory Gift.fromJson(Map<String, dynamic> j) => Gift(
        slug: j['slug'] as String,
        recipientName: j['recipient_name'] as String,
        senderName: j['sender_name'] as String,
        age: j['age'] as int?,
        letter: (j['letter'] ?? '') as String,
        reasons: List<String>.from(j['reasons'] ?? const []),
        photos: List<String>.from(j['photos'] ?? const []),
      );

  /// Works offline so you can try the experience without the backend.
  static const demo = Gift(
    slug: 'demo',
    recipientName: 'ÐÐ»Ñ‚Ð°Ð½Ð·ÑƒÐ»',
    senderName: 'Ð¥Ð°Ð¹Ñ€Ð°Ð°Ñ Ð½ÑŒ',
    age: 23,
    letter: 'Ó¨Ð½Ó©Ó©Ð´Ó©Ñ€ Ñ‡Ð¸Ð½Ð¸Ð¹ Ñ‚Ó©Ñ€ÑÓ©Ð½ Ó©Ð´Ó©Ñ€. Ð­Ð½Ñ Ó©Ð´Ñ€Ð¸Ð¹Ð³ Ñ‡Ð°Ð¼Ð´ Ð·Ð¾Ñ€Ð¸ÑƒÐ»Ð¶ Ð¾Ð½Ñ†Ð³Ð¾Ð¹ Ð±Ð¾Ð»Ð³Ð¾Ñ…Ñ‹Ð³ Ñ…Ð¸Ñ‡ÑÑÐ»ÑÑ.\n\n'
        'Ð§Ð¸ Ð¼Ð¸Ð½Ð¸Ð¹ Ð°Ð¼ÑŒÐ´Ñ€Ð°Ð»Ð´ Ð¾Ñ€Ð¶ Ð¸Ñ€ÑÐ½ÑÑÑ Ñ…Ð¾Ð¹Ñˆ ÑÐ½Ð³Ð¸Ð¹Ð½ Ó©Ð´Ñ€Ò¯Ò¯Ð´ Ð±Ò¯Ð³Ð´ Ð³ÑÑ€ÑÐ»Ñ‚ÑÐ¹, Ð´ÑƒÐ»Ð°Ð°Ñ…Ð°Ð½ Ð±Ð¾Ð»ÑÐ¾Ð½. '
        'Ð§Ð¸Ð½Ð¸Ð¹ Ð¸Ð½ÑÑÐ¼ÑÑÐ³Ð»ÑÐ» Ð¼Ð¸Ð½Ð¸Ð¹ Ñ…Ð°Ð¼Ð³Ð¸Ð¹Ð½ Ð´ÑƒÑ€Ñ‚Ð°Ð¹ Ó©Ð³Ð»Ó©Ó©, Ñ‡Ð¸Ð½Ð¸Ð¹ Ð´ÑƒÑƒ Ñ…Ð¾Ð¾Ð»Ð¾Ð¹ Ð¼Ð¸Ð½Ð¸Ð¹ Ñ…Ð°Ð¼Ð³Ð¸Ð¹Ð½ Ñ‚Ð°Ð¹Ñ‚Ð³Ð°Ñ€ÑƒÑƒÐ»Ð´Ð°Ð³ Ñ…Ó©Ð³Ð¶Ð¸Ð¼.\n\n'
        'Ð¥Ð°Ð¼Ð³Ð¸Ð¹Ð½ Ñ…ÑÑ†Ò¯Ò¯ Ò¯ÐµÐ´ Ñ‡ Ñ…Ð°Ð¶ÑƒÑƒÐ´ Ð¼Ð¸Ð½ÑŒ Ð±Ð°Ð¹Ð¶, Ð½Ð°Ð´Ð°Ð´ Ð¸Ñ‚Ð³ÑÑÑÐ½Ð´ Ñ‡Ð¸Ð½ÑŒ Ð±Ð°ÑÑ€Ð»Ð°Ð»Ð°Ð°. '
        'Ð§Ð°Ð¼Ñ‚Ð°Ð¹ Ó©Ð½Ð³Ó©Ñ€Ò¯Ò¯Ð»ÑÑÐ½ Ð¼Ó©Ñ‡ Ð±Ò¯Ñ€ Ð¼Ð¸Ð½Ð¸Ð¹ Ñ…Ð°Ð¼Ð³Ð¸Ð¹Ð½ Ò¯Ð½ÑÑ‚ Ð´ÑƒÑ€ÑÐ°Ð¼Ð¶.\n\n'
        '23 Ð½Ð°Ñ Ñ‡Ð°Ð¼Ð´ Ð°Ð· Ð¶Ð°Ñ€Ð³Ð°Ð», ÑÑ€Ò¯Ò¯Ð» ÑÐ½Ñ…, Ð¼Ó©Ñ€Ó©Ó©Ð´Ð»Ð¸Ð¹Ð½Ñ…Ó©Ó© Ð±Ò¯Ñ…Ð½Ð¸Ð¹Ð³ Ð°Ð²Ñ‡Ð¸Ñ€Ð³. '
        'Ð‘Ð¸ Ñ‡Ð¸Ð½Ð¸Ð¹ Ñ…Ð°Ð¶ÑƒÑƒÐ´ Ò¯Ñ€Ð³ÑÐ»Ð¶ Ð±Ð°Ð¹Ñ… Ð±Ð¾Ð»Ð½Ð¾.\n\n'
        'Ð¢Ó©Ñ€ÑÓ©Ð½ Ó©Ð´Ñ€Ð¸Ð¹Ð½ Ð¼ÑÐ½Ð´, Ñ…Ð°Ð¹Ñ€Ñ‚ Ð¼Ð¸Ð½ÑŒ! â¤ï¸',
    reasons: [
      'Ð§Ð¸ ÑÐ½Ð³Ð¸Ð¹Ð½ Ó©Ð´Ñ€Ò¯Ò¯Ð´Ð¸Ð¹Ð³ Ñ‡ Ð¾Ð½Ñ†Ð³Ð¾Ð¹ Ð±Ð¾Ð»Ð³Ð¾Ð´Ð¾Ð³.',
      'Ð§Ð¸Ð½Ð¸Ð¹ Ð¸Ð½ÑÑÐ´ Ð¼Ð¸Ð½Ð¸Ð¹ Ñ…Ð°Ð¼Ð³Ð¸Ð¹Ð½ Ð´ÑƒÑ€Ñ‚Ð°Ð¹ Ð´ÑƒÑƒ.',
      'Ð§Ð¸ Ð¶Ð¸Ð¶Ð¸Ð³ Ð·Ò¯Ð¹Ð»ÑÐ¸Ð¹Ð³ Ò¯Ñ€Ð³ÑÐ»Ð¶ ÑÐ°Ð½Ð°Ð¶, Ð°Ð½Ð·Ð°Ð°Ñ€Ð´Ð°Ð³.',
      'Ð§Ð°Ð¼Ñ‚Ð°Ð¹ Ñ…Ð°Ð¼Ñ‚ Ð±Ð°Ð¹Ñ…Ð°Ð´ Ð±Ð¸ Ð¸Ð»Ò¯Ò¯ Ð·Ð¾Ñ€Ð¸Ð³Ñ‚Ð¾Ð¹ Ð±Ð¾Ð»Ð´Ð¾Ð³.',
      'Ð§Ð¸ Ñ…Ð°Ð°Ð½Ð° Ð±Ð°Ð¹Ð½Ð°, Ñ‚ÑÐ½Ð´ Ð¼Ð¸Ð½Ð¸Ð¹ Ð³ÑÑ€ Ð±Ð°Ð¹Ð½Ð°.',
    ],
  );
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class GiftApi {
  /// Android emulator â†’ host machine is 10.0.2.2. On a real phone pass your
  /// computer's LAN IP:  flutter run --dart-define=API_BASE=http://192.168.1.20:8000
  static const baseUrl =
      String.fromEnvironment('API_BASE', defaultValue: 'http://127.0.0.1:8000');

  static const _timeout = Duration(seconds: 20);

  static Future<Gift> fetch(String code) async {
    final uri = Uri.parse('$baseUrl/api/gifts/${Uri.encodeComponent(code.trim().toLowerCase())}/');
    final res = await http.get(uri).timeout(_timeout);
    if (res.statusCode == 404) {
      throw ApiException('Ð˜Ð¹Ð¼ ÐºÐ¾Ð´Ñ‚Ð¾Ð¹ Ð±ÑÐ»ÑÐ³ Ð¾Ð»Ð´ÑÐ¾Ð½Ð³Ò¯Ð¹.');
    }
    if (res.statusCode != 200) {
      throw ApiException('Ð¡ÐµÑ€Ð²ÐµÑ€Ð¸Ð¹Ð½ Ð°Ð»Ð´Ð°Ð° (${res.statusCode}).');
    }
    return Gift.fromJson(jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }

  static Future<Gift> create({
    required String recipient,
    required String sender,
    int? age,
    String letter = '',
    List<String> reasons = const [],
    List<XFile> photos = const [],
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/gifts/'))
      ..fields['recipient_name'] = recipient
      ..fields['sender_name'] = sender
      ..fields['letter'] = letter
      ..fields['reasons_json'] = jsonEncode(reasons);
    if (age != null) req.fields['age'] = '$age';

    for (final p in photos) {
      final bytes = await p.readAsBytes();
      req.files.add(http.MultipartFile.fromBytes(
        'photos',
        bytes,
        filename: p.name.isEmpty ? 'photo.jpg' : p.name,
        contentType: MediaType.parse(_mime(p)),
      ));
    }

    final streamed = await req.send().timeout(const Duration(seconds: 90));
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode != 201) {
      throw ApiException('Ð‘ÑÐ»ÑÐ³ Ò¯Ò¯ÑÐ³ÑÐ¶ Ñ‡Ð°Ð´ÑÐ°Ð½Ð³Ò¯Ð¹ (${res.statusCode}).');
    }
    return Gift.fromJson(jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }

  static String _mime(XFile f) {
    final m = f.mimeType;
    if (m != null && m.startsWith('image/')) return m;
    final n = f.name.toLowerCase();
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.webp')) return 'image/webp';
    if (n.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}


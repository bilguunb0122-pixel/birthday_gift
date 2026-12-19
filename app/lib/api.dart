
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

  static const demo = Gift(
    slug: 'demo',
    recipientName: 'Алтанзул',
    senderName: 'Хайраас нь',
    age: 23,
    letter: 'Өнөөдөр чиний төрсөн өдөр. Энэ өдрийг чамд зориуллаа.',
    reasons: [
      'Чи энгийн өдрүүдийг ч онцгой болгодог.',
      'Чиний инээд миний хамгийн дуртай дуу.',
      'Чи жижиг зүйлсийг үргэлж санадаг.',
      'Чамтай хамт байхад би илүү зоригтой болдог.',
      'Чи хаана байна, тэнд миний гэр байна.',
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
  static const baseUrl = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://birthday-gift-api-7776.onrender.com',
  );

  static const _timeout = Duration(seconds: 20);

  static Future<Gift> fetch(String code) async {
    final uri = Uri.parse(
      '$baseUrl/api/gifts/${Uri.encodeComponent(code.trim().toLowerCase())}/',
    );

    final res = await http.get(uri).timeout(_timeout);

    if (res.statusCode == 404) {
      throw ApiException('Ийм кодтой бэлэг олдсонгүй.');
    }

    if (res.statusCode != 200) {
      throw ApiException('Серверийн алдаа (${res.statusCode}).');
    }

    return Gift.fromJson(
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
    );
  }

  static Future<Gift> create({
    required String recipient,
    required String sender,
    int? age,
    String letter = '',
    List<String> reasons = const [],
    List<XFile> photos = const [],
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/gifts/'),
    )
      ..fields['recipient_name'] = recipient
      ..fields['sender_name'] = sender
      ..fields['letter'] = letter
      ..fields['reasons_json'] = jsonEncode(reasons);

    if (age != null) {
      req.fields['age'] = '$age';
    }

    for (final p in photos) {
      final bytes = await p.readAsBytes();

      req.files.add(
        http.MultipartFile.fromBytes(
          'photos',
          bytes,
          filename: p.name.isEmpty ? 'photo.jpg' : p.name,
          contentType: MediaType.parse(_mime(p)),
        ),
      );
    }

    final streamed = await req.send().timeout(
      const Duration(seconds: 90),
    );

    final res = await http.Response.fromStream(streamed);

    if (res.statusCode != 201) {
      throw ApiException(
        'Бэлэг үүсгэж чадсангүй (${res.statusCode}).',
      );
    }

    return Gift.fromJson(
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
    );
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


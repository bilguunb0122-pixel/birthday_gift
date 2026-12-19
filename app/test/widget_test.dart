import 'package:flutter_test/flutter_test.dart';

import 'package:birthday_gift/api.dart';

void main() {
  test('demo gift has content', () {
    expect(Gift.demo.reasons, isNotEmpty);
    expect(Gift.demo.recipientName, 'Alex');
  });
}

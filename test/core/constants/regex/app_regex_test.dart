import 'package:flutter_rasp/src/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRegex.sha256Hex', () {
    test('matches 64 hexadecimal characters in any case', () {
      expect(AppRegex.sha256Hex.hasMatch('a1B2' * 16), isTrue);
    });

    test('rejects other lengths', () {
      expect(AppRegex.sha256Hex.hasMatch('a' * 63), isFalse);
      expect(AppRegex.sha256Hex.hasMatch('a' * 65), isFalse);
    });

    test('rejects separators and non-hexadecimal characters', () {
      expect(AppRegex.sha256Hex.hasMatch('${'a' * 62}:a'), isFalse);
      expect(AppRegex.sha256Hex.hasMatch('g' * 64), isFalse);
    });
  });
}

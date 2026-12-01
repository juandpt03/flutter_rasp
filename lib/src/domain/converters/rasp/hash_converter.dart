import 'dart:convert';

import 'package:flutter_rasp/src/core/constants/regex/regex.dart';

const hashConverter = HashConverter._();

/// Utility for converting SHA-256 hashes between hex and Base64 formats.
///
/// Use this to prepare signing certificate hashes for `AndroidRaspConfig`:
///
/// ```dart
/// final base64Hash = hashConverter.fromSha256toBase64(
///   'A1:B2:C3:...',
/// );
/// ```
class HashConverter {
  const HashConverter._();

  static const _separator = ':';
  static const _sha256Bytes = 32;
  static const _hexRadix = 16;
  static const _hexDigitsPerByte = 2;

  /// Converts a SHA-256 hex string to Base64.
  String fromSha256toBase64(String value) {
    final cleaned = value.replaceAll(_separator, '');
    if (!isValidSha256Format(cleaned)) {
      throw const FormatException('Value is not a valid SHA-256 hex string.');
    }
    return base64.encode(_hexDecode(cleaned));
  }

  String fromBase64toSha256(String value) {
    final bytes = base64.decode(value);
    if (bytes.length != _sha256Bytes) {
      throw const FormatException('Decoded value is not 32 bytes (SHA-256).');
    }
    return bytes
        .map(
          (byte) => byte
              .toRadixString(_hexRadix)
              .padLeft(_hexDigitsPerByte, '0')
              .toUpperCase(),
        )
        .join(_separator);
  }

  bool isValidSha256Format(String value) => AppRegex.sha256Hex.hasMatch(value);

  bool isValidBase64Sha256(String value) {
    try {
      return base64.decode(value).length == _sha256Bytes;
    } on FormatException {
      return false;
    }
  }

  List<int> _hexDecode(String hex) => [
    for (var index = 0; index < hex.length; index += _hexDigitsPerByte)
      int.parse(
        hex.substring(index, index + _hexDigitsPerByte),
        radix: _hexRadix,
      ),
  ];
}

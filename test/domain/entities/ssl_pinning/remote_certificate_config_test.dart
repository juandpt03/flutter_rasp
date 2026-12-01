import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RemoteCertificateConfig', () {
    test('validate() rejects non-http(s) url', () {
      final bad = RemoteCertificateConfig(url: Uri.parse('ftp://x/cert.pem'));
      expect(bad.validate, throwsArgumentError);
    });

    test('validate() rejects a plain certificate over http', () {
      final bad = RemoteCertificateConfig(url: Uri.parse('http://x/cert.pem'));
      expect(bad.validate, throwsArgumentError);
    });

    test('validate() rejects an extensionless plain endpoint over http', () {
      final bad = RemoteCertificateConfig(url: Uri.parse('http://x/cert'));
      expect(bad.validate, throwsArgumentError);
    });

    test('validate() accepts an encrypted certificate over http', () {
      final encrypted = RemoteCertificateConfig(
        url: Uri.parse('http://10.0.2.2:8787/cert.enc'),
        passphrase: 'secret',
      );
      expect(encrypted.validate, returnsNormally);
    });

    test('validate() rejects non-positive timeout', () {
      final bad = RemoteCertificateConfig(
        url: Uri.parse('https://x/cert.pem'),
        timeout: Duration.zero,
      );
      expect(bad.validate, throwsArgumentError);
    });

    test('validate() rejects empty passphrase', () {
      final bad = RemoteCertificateConfig(
        url: Uri.parse('https://x/cert.enc'),
        passphrase: ' ',
      );
      expect(bad.validate, throwsArgumentError);
    });

    test('validate() rejects .enc endpoint without passphrase', () {
      final bad = RemoteCertificateConfig(url: Uri.parse('https://x/cert.enc'));
      expect(bad.validate, throwsArgumentError);
    });

    test('validate() rejects passphrase with a plain endpoint', () {
      final bad = RemoteCertificateConfig(
        url: Uri.parse('https://x/cert.pem'),
        passphrase: 'secret',
      );
      expect(bad.validate, throwsArgumentError);
    });

    test('validate() accepts extensionless endpoint with any mode', () {
      final plain = RemoteCertificateConfig(url: Uri.parse('https://x/cert'));
      final encrypted = RemoteCertificateConfig(
        url: Uri.parse('https://x/cert'),
        passphrase: 'secret',
      );
      expect(plain.validate, returnsNormally);
      expect(encrypted.validate, returnsNormally);
    });
  });
}

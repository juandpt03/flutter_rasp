import 'package:flutter_rasp/src/domain/extensions/extensions.dart';

/// Configuration for downloading a pinned certificate from a remote
/// endpoint.
///
/// The certificate format depends on the file and [passphrase]: plain PEM
/// when [passphrase] is `null`, encrypted (`.enc`) when provided.
///
/// Plain certificates require an `https` [url] and are trusted through the
/// device's certificate store, so a CA installed on the device can still
/// replace them. Prefer encrypted certificates: they are authenticated with
/// your passphrase and can't be forged in transit.
class RemoteCertificateConfig {
  const RemoteCertificateConfig({
    required this.url,
    this.headers = const {},
    this.timeout = const Duration(seconds: 10),
    this.passphrase,
  });

  static const _secureScheme = 'https';
  static const _plainScheme = 'http';

  /// Endpoint that serves the certificate.
  final Uri url;

  /// Extra HTTP headers sent with the download request.
  final Map<String, String> headers;

  /// Timeout applied to the download request.
  final Duration timeout;

  /// Required when the endpoint serves an encrypted certificate.
  final String? passphrase;

  bool get isEncrypted => passphrase != null;

  void validate() {
    if (url.scheme != _secureScheme && url.scheme != _plainScheme) {
      throw ArgumentError(
        'Certificate endpoint must use http or https. Got: $url',
      );
    }
    if (!isEncrypted && url.scheme != _secureScheme) {
      throw ArgumentError(
        'Plain certificates must be downloaded over https. Got: $url. '
        'Use https or an encrypted (.enc) certificate with a passphrase.',
      );
    }
    if (timeout <= Duration.zero) {
      throw ArgumentError('Timeout must be greater than zero.');
    }
    if (passphrase case final value? when value.trim().isEmpty) {
      throw ArgumentError('Passphrase must not be empty when provided.');
    }
    if (isEncrypted && url.path.isPlainCertificate) {
      throw ArgumentError(
        'Encrypted mode requires an .enc endpoint. Got: $url. '
        'Remove the passphrase for plain certificates.',
      );
    }
    if (!isEncrypted && url.path.isEncryptedCertificate) {
      throw ArgumentError(
        'Endpoint serves an encrypted certificate: $url. '
        'Provide a passphrase.',
      );
    }
  }
}

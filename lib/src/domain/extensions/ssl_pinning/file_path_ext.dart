extension FilePathExt on String {
  static const _extensionSeparator = '.';
  static const _plainExtensions = {'.pem', '.crt', '.cer'};
  static const _encryptedExtension = '.enc';

  String get fileExtension {
    final dot = lastIndexOf(_extensionSeparator);
    return dot == -1 ? '' : substring(dot).toLowerCase();
  }

  bool get isPlainCertificate => _plainExtensions.contains(fileExtension);

  bool get isEncryptedCertificate => fileExtension == _encryptedExtension;
}

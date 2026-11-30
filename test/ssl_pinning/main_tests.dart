import 'package:flutter_test/flutter_test.dart';

import 'certificate_decryptor_test.dart' as certificate_decryptor_test;
import 'remote_certificate_test.dart' as remote_certificate_test;
import 'ssl_pinning_client_test.dart' as ssl_pinning_client_test;

void main() {
  group('certificate_decryptor_test', certificate_decryptor_test.main);
  group('remote_certificate_test', remote_certificate_test.main);
  group('ssl_pinning_client_test', ssl_pinning_client_test.main);
}

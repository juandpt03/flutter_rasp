import 'package:flutter_test/flutter_test.dart';

import 'remote_certificate_config_test.dart' as remote_certificate_config_test;
import 'ssl_pinning_config_test.dart' as ssl_pinning_config_test;

void main() {
  group('remote_certificate_config_test', remote_certificate_config_test.main);
  group('ssl_pinning_config_test', ssl_pinning_config_test.main);
}

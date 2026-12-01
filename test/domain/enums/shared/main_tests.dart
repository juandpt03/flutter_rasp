import 'package:flutter_test/flutter_test.dart';

import 'host_platform_test.dart' as host_platform_test;
import 'rasp_error_code_test.dart' as rasp_error_code_test;

void main() {
  group('host_platform_test', host_platform_test.main);
  group('rasp_error_code_test', rasp_error_code_test.main);
}

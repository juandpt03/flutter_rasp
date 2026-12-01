import 'package:flutter_test/flutter_test.dart';

import 'rasp/main_tests.dart' as rasp_main;
import 'reporting/main_tests.dart' as reporting_main;
import 'ssl_pinning/main_tests.dart' as ssl_pinning_main;

void main() {
  group('rasp', rasp_main.main);
  group('reporting', reporting_main.main);
  group('ssl_pinning', ssl_pinning_main.main);
}

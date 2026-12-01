import 'package:flutter_test/flutter_test.dart';

import 'rasp/main_tests.dart' as rasp_main;
import 'reporting/main_tests.dart' as reporting_main;
import 'shared/main_tests.dart' as shared_main;

void main() {
  group('rasp', rasp_main.main);
  group('reporting', reporting_main.main);
  group('shared', shared_main.main);
}

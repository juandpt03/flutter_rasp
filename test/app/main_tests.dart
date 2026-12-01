import 'package:flutter_test/flutter_test.dart';

import 'di/main_tests.dart' as di_main;
import 'flutter_rasp_reporter_test.dart' as flutter_rasp_reporter_test;
import 'flutter_rasp_test.dart' as flutter_rasp_test;
import 'rasp_reporter_test.dart' as rasp_reporter_test;

void main() {
  group('di', di_main.main);
  group('flutter_rasp_reporter_test', flutter_rasp_reporter_test.main);
  group('flutter_rasp_test', flutter_rasp_test.main);
  group('rasp_reporter_test', rasp_reporter_test.main);
}

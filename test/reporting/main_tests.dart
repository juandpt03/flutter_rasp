import 'package:flutter_test/flutter_test.dart';

import 'flutter_rasp_reporter_integration_test.dart'
    as flutter_rasp_reporter_integration_test;
import 'rasp_reporter_test.dart' as rasp_reporter_test;
import 'reporter_config_test.dart' as reporter_config_test;

void main() {
  group(
    'flutter_rasp_reporter_integration_test',
    flutter_rasp_reporter_integration_test.main,
  );
  group('rasp_reporter_test', rasp_reporter_test.main);
  group('reporter_config_test', reporter_config_test.main);
}

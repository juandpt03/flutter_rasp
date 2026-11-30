import 'package:flutter_test/flutter_test.dart';

import 'callbacks/main_tests.dart' as callbacks_main;
import 'enums/main_tests.dart' as enums_main;
import 'errors/main_tests.dart' as errors_main;
import 'extensions/main_tests.dart' as extensions_main;
import 'flutter_rasp_test.dart' as flutter_rasp_test;
import 'models/main_tests.dart' as models_main;
import 'reporting/main_tests.dart' as reporting_main;
import 'ssl_pinning/main_tests.dart' as ssl_pinning_main;
import 'utils/main_tests.dart' as utils_main;

void main() {
  group('callbacks', callbacks_main.main);
  group('enums', enums_main.main);
  group('errors', errors_main.main);
  group('extensions', extensions_main.main);
  group('flutter_rasp_test', flutter_rasp_test.main);
  group('models', models_main.main);
  group('reporting', reporting_main.main);
  group('ssl_pinning', ssl_pinning_main.main);
  group('utils', utils_main.main);
}

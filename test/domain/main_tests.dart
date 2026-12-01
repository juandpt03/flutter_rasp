import 'package:flutter_test/flutter_test.dart';

import 'converters/main_tests.dart' as converters_main;
import 'entities/main_tests.dart' as entities_main;
import 'enums/main_tests.dart' as enums_main;
import 'errors/main_tests.dart' as errors_main;
import 'extensions/main_tests.dart' as extensions_main;
import 'gateways/main_tests.dart' as gateways_main;

void main() {
  group('converters', converters_main.main);
  group('entities', entities_main.main);
  group('enums', enums_main.main);
  group('errors', errors_main.main);
  group('extensions', extensions_main.main);
  group('gateways', gateways_main.main);
}

import 'package:flutter_test/flutter_test.dart';

import 'app/main_tests.dart' as app_main;
import 'architecture/main_tests.dart' as architecture_main;
import 'core/main_tests.dart' as core_main;
import 'domain/main_tests.dart' as domain_main;
import 'infrastructure/main_tests.dart' as infrastructure_main;

void main() {
  group('app', app_main.main);
  group('architecture', architecture_main.main);
  group('core', core_main.main);
  group('domain', domain_main.main);
  group('infrastructure', infrastructure_main.main);
}

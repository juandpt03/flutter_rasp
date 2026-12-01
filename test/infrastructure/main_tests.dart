import 'package:flutter_test/flutter_test.dart';

import 'datasources/main_tests.dart' as datasources_main;
import 'repositories/main_tests.dart' as repositories_main;

void main() {
  group('datasources', datasources_main.main);
  group('repositories', repositories_main.main);
}

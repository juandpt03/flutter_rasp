import 'package:flutter_test/flutter_test.dart';

import 'rasp_config_test.dart' as rasp_config_test;
import 'rasp_result_test.dart' as rasp_result_test;
import 'ssl_pinning_config_test.dart' as ssl_pinning_config_test;
import 'threat_policy_test.dart' as threat_policy_test;

void main() {
  group('rasp_config_test', rasp_config_test.main);
  group('rasp_result_test', rasp_result_test.main);
  group('ssl_pinning_config_test', ssl_pinning_config_test.main);
  group('threat_policy_test', threat_policy_test.main);
}

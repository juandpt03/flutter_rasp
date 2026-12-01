import 'package:flutter_test/flutter_test.dart';

import 'android_config_test.dart' as android_config_test;
import 'ios_config_test.dart' as ios_config_test;
import 'rasp_config_keys_test.dart' as rasp_config_keys_test;
import 'rasp_config_test.dart' as rasp_config_test;
import 'rasp_result_test.dart' as rasp_result_test;
import 'threat_callback_test.dart' as threat_callback_test;
import 'threat_policy_test.dart' as threat_policy_test;

void main() {
  group('android_config_test', android_config_test.main);
  group('ios_config_test', ios_config_test.main);
  group('rasp_config_keys_test', rasp_config_keys_test.main);
  group('rasp_config_test', rasp_config_test.main);
  group('rasp_result_test', rasp_result_test.main);
  group('threat_callback_test', threat_callback_test.main);
  group('threat_policy_test', threat_policy_test.main);
}

import 'package:flutter_rasp/flutter_rasp.dart';

FlutterRasp freshRasp() {
  final rasp = FlutterRasp.instance;
  // ignore: invalid_use_of_visible_for_testing_member
  rasp.resetForTesting();
  return rasp;
}

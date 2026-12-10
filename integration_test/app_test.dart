// On-device integration tests: the app's real routes, views and controllers
// over in-memory fakes, run on an Android phone or emulator (or an iPhone).
//
//   flutter test integration_test -d <device id>
//
// They are the cross-module suites from test/integration/, so the same
// flows also run on the computer with `flutter test`:
// - app_flows: verify email countdown, first car without km per week, the
//   Home scan button through Scan and Confirm, Maintenance, More (Arabic,
//   light theme).
// - combined_flows: Eyad's cars and Home with Pola's scan and reminder
//   scheduler and Sherif's maintenance.
// - maintenance_with_module2: Sherif's maintenance and reminders inside
//   Eyad's app shell.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/integration/app_flows_test.dart' as app_flows;
import '../test/integration/combined_flows_test.dart' as combined_flows;
import '../test/integration/maintenance_with_module2_test.dart'
    as maintenance_with_module2;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('app flows', app_flows.main);
  group('combined flows', combined_flows.main);
  group('maintenance with module 2', maintenance_with_module2.main);
}

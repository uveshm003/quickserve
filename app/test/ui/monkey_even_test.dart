import 'package:flutter_test/flutter_test.dart';

import 'quickserve_world.dart';
import 'ui_harness.dart';

/// Random use of the whole app. See [monkey]. The seeds take turns with a good
/// server and one on a bad day, and with every way a payment can end.
///
///     MONKEY_RUNS=40 flutter test -j 2 test/ui/monkey_even_test.dart test/ui/monkey_odd_test.dart
void main() {
  setUpAll(prepareQuickServe);
  for (var seed = 0; seed < monkeyRuns(10); seed += 2) {
    testWidgets('random use, seed $seed', (tester) => useAtRandom(tester, seed));
  }
}

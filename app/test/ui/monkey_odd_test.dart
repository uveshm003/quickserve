import 'package:flutter_test/flutter_test.dart';

import 'quickserve_world.dart';
import 'ui_harness.dart';

/// The other half of the seeds in monkey_even_test.dart, so the two run side by side.
void main() {
  setUpAll(prepareQuickServe);
  for (var seed = 1; seed < monkeyRuns(10); seed += 2) {
    testWidgets('random use, seed $seed', (tester) => useAtRandom(tester, seed));
  }
}

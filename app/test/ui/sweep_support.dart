import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sample_backend.dart';
import 'quickserve_world.dart';
import 'ui_harness.dart';

/// Flutter's own calendar makes its days this small on a narrow phone.
final _calendarDay = RegExp(r'^\d+, \w+day, ');

typedef Steps = Future<void> Function(WidgetTester tester);

/// Declares a test that sweeps each of [scenes]: a page, and what to do once it is up.
void pages(String name, List<(String, Widget, Steps?)> scenes, {bool cart = false, void Function(SampleBackend backend)? server}) {
  testWidgets(name, (tester) async {
    await sweep(
      tester,
      [
        for (final (label, page, steps) in scenes)
          Scene('$name $label', () {
            final backend = freshStart(cart: cart);
            server?.call(backend);
            return page;
          }, arrange: steps),
      ],
      wrap: quickServe,
      smallByNature: _calendarDay,
    );
  });
}

/// Opens [route] from the page that is up.
Steps push(String route, [Object? arguments]) => (tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(route, arguments: arguments);
  await settle(tester, rounds: 6);
};

/// Presses each of [labels] in turn, scrolling to it if need be. Runs [first] before that.
Steps press(List<String> labels, {Steps? first}) => (tester) async {
  await settle(tester, rounds: 5);
  await first?.call(tester);
  for (final label in labels) {
    final target = find.text(label);
    for (var i = 0; i < 40 && target.evaluate().isEmpty; i++) {
      await tester.drag(_page(), const Offset(0, -150));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.ensureVisible(target.last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(target.last);
    await settle(tester, rounds: 6);
  }
};

/// [first], then a scroll to the bottom.
Steps toEnd([Steps? first]) => (tester) async {
  await settle(tester, rounds: 5);
  await first?.call(tester);
  for (var i = 0; i < 4; i++) {
    await tester.drag(_page(), const Offset(0, -3000));
    await settle(tester);
  }
};

/// The largest thing on screen that scrolls up and down.
Finder _page() {
  double area(Element e) => e.size!.width * e.size!.height;
  final all = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable().evaluate();
  final largest = all.reduce((a, b) => area(b) > area(a) ? b : a);
  return find.byElementPredicate((e) => e == largest);
}

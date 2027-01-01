import 'package:flutter_test/flutter_test.dart';
import 'package:quick_serve_flutter/screens/home_shell.dart';
import 'package:quick_serve_flutter/screens/saved_addresses_screen.dart';

import 'quickserve_world.dart';
import 'sweep_support.dart';

/// What opens over a page, at every size and text scale.
void main() {
  setUpAll(prepareQuickServe);

  pages('over a page', [
    ('category', const HomeShell(), press(['Cleaning'])),
    ('log out', const HomeShell(initialIndex: 2), press(['Log out'])),
    ('add address', const SavedAddressesScreen(), press(['Add address'])),
    ('add address wrong', const SavedAddressesScreen(), press(['Add address', 'Save address'])),
    (
      'address options',
      const SavedAddressesScreen(),
      (tester) async {
        await tester.tap(find.byTooltip('Options for Work'));
        await tester.pump(const Duration(milliseconds: 400));
      },
    ),
  ]);
}

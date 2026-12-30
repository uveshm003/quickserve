import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:quick_serve_flutter/core/network/api_client.dart';
import 'package:quick_serve_flutter/core/theme/app_theme.dart';
import 'package:quick_serve_flutter/main.dart';
import 'package:quick_serve_flutter/services/booking_api_service.dart';
import 'package:quick_serve_flutter/services/cart_state_service.dart';
import 'package:quick_serve_flutter/services/home_api_service.dart';

import 'sample_backend.dart';

/// Signs in, empties the cart and points the app at a fresh [SampleBackend].
SampleBackend resetApp() {
  FlutterSecureStorage.setMockInitialValues({'access_token': 'access', 'refresh_token': 'refresh', 'onboarding_seen': 'true'});
  CartStateService.clearCart();
  BookingApiService.clear();
  HomeApiService.latest = null;
  final backend = SampleBackend();
  ApiClient.instance = ApiClient(httpClient: MockClient(backend.handle));
  return backend;
}

/// The real fonts, so text is as wide in tests as on a phone.
Future<void> loadAppFonts() async {
  await (FontLoader('AnekLatin')..addFont(rootBundle.load('assets/fonts/AnekLatin.ttf'))).load();
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

/// Shows [screen] with the app's theme and routes.
Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(390, 844), double textScale = 1}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  // A new key drops the pages and sheets of the previous screen.
  await tester.pumpWidget(MaterialApp(key: UniqueKey(), theme: buildAppTheme(), routes: appRoutes, home: screen));
  await settle(tester);
}

/// Lets requests, debounces and page transitions finish. `pumpAndSettle` would wait forever on a
/// spinner or the banner timer.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

# QuickServe app

Flutter customer app for QuickServe: onboarding, OTP login, the home feed, service menus, cart, checkout with Razorpay or cash on delivery, bookings, offers, search, saved addresses and profile. Android is the primary target, and it is portrait-only.

## Run it

```bash
flutter pub get
flutter run --dart-define=RAZORPAY_KEY_ID=rzp_test_xxxxxxxxxxxx
```

The app uses the hosted backend unless you say otherwise. For a backend on your own machine, from the Android emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081/api/v1
```

Plain `http` works in debug builds only.

## Check it

```bash
dart format lib test
flutter analyze
flutter test
```

`test/screens_walkthrough_test.dart` opens every screen at five sizes and text scales, and `test/booking_flow_test.dart` books a service from Home to the receipt. Both use the sample backend in `test/support/`.

## Docs

[`docs/`](docs) covers the [architecture](docs/architecture.md), [API contracts](docs/api-contracts.md), [data models](docs/data-models.md), [components](docs/component-inventory.md) and the [development guide](docs/development-guide.md), including release builds.

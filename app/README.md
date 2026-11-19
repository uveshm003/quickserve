# QuickServe app

Flutter customer app for QuickServe: onboarding, OTP login, the home feed, service menus, cart, checkout with Razorpay or cash on delivery, bookings, offers, search, saved addresses and profile. Android is the primary target, and it is portrait-only.

## Run it

```bash
flutter pub get
flutter run --dart-define=RAZORPAY_KEY_ID=rzp_test_xxxxxxxxxxxx
```

The API base URL is set in [`lib/core/constants/api_constants.dart`](lib/core/constants/api_constants.dart). It points to the hosted backend; change it to `http://10.0.2.2:8081/api/v1` to use a backend running on your machine from the Android emulator.

## Check it

```bash
flutter analyze
flutter test
```

## Docs

[`docs/`](docs) covers the [architecture](docs/architecture.md), [API contracts](docs/api-contracts.md), [data models](docs/data-models.md), [components](docs/component-inventory.md) and the [development guide](docs/development-guide.md), including release builds.

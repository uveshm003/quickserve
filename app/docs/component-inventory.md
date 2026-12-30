# QuickServe — Component Inventory

> Screens and reusable widgets in `lib/`. Updated 2026-12-30. All visuals use design tokens from `core/theme/app_theme.dart`.

## Screens (route targets) — `lib/screens/`

| Screen | Route | Purpose | Services used |
|---|---|---|---|
| `OnboardingScreen` | `/onboarding` | First run, one page; marks `onboarding_seen`, → login | `AuthService.markOnboardingSeen` |
| `LoginScreen` | `/login` | Mobile + OTP login (request → verify) | `AuthApiService.requestOtp / verifyOtp` |
| `HomeScreen` | `/home` | Area, search box, the visit under way, services, banners, sections, one offer, and the cart when it has something in it | `HomeApiService`, `BookingApiService`, `OffersApiService`, `CartStateService` |
| `MenuScreen` | `/menu` | Offerings with their packages; Add turns into a stepper; one subcategory per cart; dock with the total | `MenuApiService.fetchMenu`, `CartStateService` |
| `CartScreen` | `/cart` | Review cart, change quantities, validate pricing, → checkout | `CartApiService.validateCart`, `CartStateService` |
| `CheckoutScreen` | (pushed) | Pick a day, an hour and a payment option, place the order, Razorpay | `PaymentApiService`, `OrderApiService`, `RazorpayService` |
| `OrderPlacedScreen` | (pushed) | The date and time of the visit, then the receipt; replaces checkout so an order cannot be placed twice | `BookingApiService` |
| `ProfileScreen` | `/profile` | Account: name, mobile, email, member since; offers, addresses, payment methods, help; log out | `ProfileApiService` (mock), `AuthService` |
| `BookingsScreen` | `/bookings` | Bookings under Today, Coming up and Before, with a three-step status track | `BookingApiService` (mock) |
| `SearchScreen` | `/search` | Search-as-you-type over the services on the homepage; a result opens its menu | `SearchApiService` (looks through `HomeApiService`) |
| `OffersScreen` | `/offers` | Offers as rows, each with a code to copy | `OffersApiService` (mock) |

The first route is chosen at runtime by `SplashScreen` in `main.dart` (onboarding → login → home).

**Tabs:** `HomeShell` keeps Home, Bookings and Account alive in an `IndexedStack`. `/home` takes an optional tab index as its argument, so "See booking" can open Bookings. Search and Offers are pushed pages. `Profile`, `Booking` and `Offers` return **mock** data; each file documents the one-method swap to a real endpoint. Search is real, but only covers what the homepage lists.

## Shared widgets — `lib/widgets/`

| Widget | Type | Role |
|---|---|---|
| `QuickServeLogo`, `QuickServeWordmark` | Stateless | The mark, a Q that is also a clock, alone or with the name. Drawn for petrol |
| `Panel`, `PanelTitle`, `PanelList`, `LinedRows`, `ValueRow` | Stateless | The page: full-width white panels with a gap between them, and rows with a line between them |
| `PriceRow`, `SectionPanel` | Stateless | A service with its price in the right-hand column, and a panel of them |
| `ServiceList` | Stateless | The categories on Home; one with several subcategories opens a sheet |
| `BannerPanel` | Stateless | Home banners, one under another |
| `OfferRow` | Stateless | An offer and its code to copy |
| `Dock` | Stateless | The amount, what it is for, and the next step, fixed at the bottom |
| `QuantityControl` | Stateless | Add, which turns into a stepper |
| `TimePickerPanel` | Stateless | The day and the hour of a visit. Also holds the notice and the days ahead |
| `StatusTrack` | Stateless | How far along a booking is |
| `RowsLoader`, `EmptyState`, `AppErrorView`, `ProblemPanel` | - | Loading, nothing here, a page that failed, and one part that failed |
| `AppImage` | Stateless | Picture from the server, with a plain block when it is missing |
| `showMessage`, `confirmDialog`, `showAppSheet` | Functions | Snackbar, yes/no dialog and bottom sheet |
| `AppBottomNav` | Stateless | Bottom navigation bar |

## Menu content-section widgets — `lib/widgets/menu/`

Building blocks for the offering detail experience. `ContentSectionView` picks a layout from `ContentSection.type` (see [Data Models](./data-models.md)).

| Widget | Type | Role |
|---|---|---|
| `OfferingPanel` | Stateless | One offering in the menu |
| `PackageRows` | Stateless | Its packages, each with a price and Add |
| `OfferingDetailSheet` | Stateless | Contents of the details sheet: packages, then content sections |
| `ContentSectionView` | Stateless | One block of details: `steps`, `brands`, `technician_card`, `faq`, `icon_list`, `bullet_list` or `exclusion_list` |
| `FaqList` | Stateless | Questions that open to show their answers; also used on Help |

## Design system primitives — `core/theme/app_theme.dart`

| Token group | Provides |
|---|---|
| `AppColors` | `petrol` (header, next step), `deep` (dock), `wash` (choices), `floor` (gaps between panels), `ink` and `inkSoft` for text, `line`, and `success` / `danger`. `marigold` means a visit is under way and nothing else |
| `AppText` | `display`, `h1`, `h2`, `title`, `body`, `bodyMuted`, `caption`, `label`, `button`, `figures(size)`, all in Anek Latin, a bundled variable font. `figures` is for prices, dates and times |
| `AppSpacing` | `xs`(4) → `xxxl`(32) |
| `AppLayout` | `contentWidth` (640) and `isLargeText` |
| `AppRadius` | `control`(8) on what can be pressed, `sheet`(16). Panels are square, and only sheets have a shadow |
| `buildAppTheme()` | Material 3 `ThemeData`. `FilledButton` is the next step, `FilledButton.tonal` a choice, `TextButton` anything smaller |

## Reuse guidance

- **New screen?** Build it from `PanelList` and `Panel`, not cards. Use `RowsLoader` / `AppErrorView` for async states; style only with `AppColors`/`AppText`/`AppSpacing`/`AppRadius`.
- **New offering content type?** Add a `ContentSection.type` case to `ContentSectionView`.
- **New backend call?** Add a `*ApiService` static method following the §3.1 pattern in [Architecture](./architecture.md).

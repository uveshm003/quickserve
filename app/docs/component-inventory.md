# QuickServe — Component Inventory

> Screens and reusable widgets in `lib/`. Deep scan 2026-06-26. All visuals use design tokens from `core/theme/app_theme.dart`.

## Screens (route targets) — `lib/screens/`

| Screen | Route | Purpose | Services used |
|---|---|---|---|
| `OnboardingScreen` | `/onboarding` | First run, one page; marks `onboarding_seen`, → login | `AuthService.markOnboardingSeen` |
| `LoginScreen` | `/login` | Mobile + OTP login (request → verify) | `AuthApiService.requestOtp / verifyOtp` |
| `HomeScreen` | `/home` | Area picker, search box, banners, categories, sections | `HomeApiService.fetchHomepage` |
| `MenuScreen` | `/menu` | Subcategory offerings; add-to-cart; single-subcategory guard; sticky checkout bar | `MenuApiService.fetchMenu`, `CartStateService` |
| `CartScreen` | `/cart` | Review cart, change quantities, validate pricing, → checkout | `CartApiService.validateCart`, `CartStateService` |
| `CheckoutScreen` | (pushed) | Pick a time and a payment option, place the order, Razorpay | `PaymentApiService`, `OrderApiService`, `RazorpayService` |
| `OrderPlacedScreen` | (pushed) | The receipt; replaces checkout so an order cannot be placed twice | `BookingApiService` |
| `ProfileScreen` | `/profile` | Account: header (avatar/name/mobile/verified), email + member-since, action rows, logout | `ProfileApiService` (mock), `AuthService` |
| `BookingsScreen` | `/bookings` | Booking history list with status chips, pull-to-refresh, empty state | `BookingApiService` (mock) |
| `SearchScreen` | `/search` | Search-as-you-type over the services on the homepage; a result opens its menu | `SearchApiService` (looks through `HomeApiService`) |
| `OffersScreen` | `/offers` | Promo/coupon cards with copy-code | `OffersApiService` (mock) |

The first route is chosen at runtime by `SplashScreen` in `main.dart` (onboarding → login → home).

**Bottom nav wiring:** all five `AppBottomNav` tabs are now live — each navigates via `pushReplacementNamed` (`_routes` maps index→route). The "coming soon" snackbar remains only as a defensive fallback for any unmapped index. `Profile`, `Booking` and `Offers` return **mock** data; each file documents the one-method swap to a real endpoint. Search is real, but only covers what the homepage lists.

## Shared widgets — `lib/widgets/`

| Widget | Type | Role |
|---|---|---|
| `QuickServeLogo` | Stateless | Brand mark: a black Q on a yellow plate |
| `QuickServeWordmark` | Stateless | Brand wordmark |
| `AppLoader` | Stateless | Standard loading spinner |
| `EmptyState` | Stateless | Nothing here, and what to do about it |
| `AppErrorView` | Stateless | Standard error state (message, retry, optional second action) |
| `AppCard`, `AppTag`, `IconPlate`, `TileGrid` | Stateless | Building blocks: bordered card, label, icon square, grid of equal tiles |
| `AppImage` | Stateless | Picture from the server, with a plain block when it is missing |
| `showMessage`, `confirmDialog` | Functions | Snackbar and yes/no dialog |
| `AppBottomNav` | Stateless | Bottom navigation bar |
| `BannerCarousel` | Stateful | Home promotional banners; stops turning over once swiped |
| `CategoryGrid` (+ `_SubcategorySheet`) | Stateless | Category grid; tapping opens subcategory bottom sheet |
| `SectionRow` | Stateless | Horizontal "section" row on home (e.g. Most Booked) |
| `ServiceCard` | Stateless | Offering tile (image, name, price, rating) |
| `PayBar` | Stateless | Sticky bottom pay/checkout bar |

## Menu content-section widgets — `lib/widgets/menu/`

Building blocks for the offering detail experience. `ContentSectionView` picks a layout from `ContentSection.type` (see [Data Models](./data-models.md)).

| Widget | Type | Role |
|---|---|---|
| `OfferingCard` | Stateless | Offering summary card in the menu list |
| `OfferingDetailSheet` | Stateless | Bottom sheet with full offering detail (renders content sections) |
| `AddToCartSheet` | Stateful | Choose a package |
| `ContentSectionView` | Stateless | One block of details: `steps`, `brands`, `technician_card`, `faq`, `icon_list`, `bullet_list` or `exclusion_list` |
| `FaqList` | Stateless | Questions that open to show their answers; also used on Help |

## Design system primitives — `core/theme/app_theme.dart`

| Token group | Provides |
|---|---|
| `AppColors` | `yellow` (actions, selection) and `ink` (text, bars), cool greys (`page`, `fill`, `line`, `muted`), status colours with a `Soft` background each |
| `AppText` | `display`, `h1`, `h2`, `title`, `body`, `bodyMuted`, `caption`, `tag`, `button`, `figures(size)`, all in Archivo, a bundled variable font |
| `AppSpacing` | `xs`(4) → `xxxl`(32) |
| `AppRadius` | `sm`(3), `md`(4), `lg`(8). There are no shadows; cards have a border |
| `buildAppTheme()` | Material 3 `ThemeData`: black app bar, yellow `ElevatedButton` with black text, black-bordered `OutlinedButton`, input/card/chip/sheet/snackbar themes |

## Reuse guidance

- **New screen?** Use `AppLoader` / `AppErrorView` for async states; style only with `AppColors`/`AppText`/`AppSpacing`/`AppRadius`.
- **New offering content type?** Add a `ContentSection.type` case to `ContentSectionView`.
- **New backend call?** Add a `*ApiService` static method following the §3.1 pattern in [Architecture](./architecture.md).

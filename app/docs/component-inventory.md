# QuickServe — Component Inventory

> Screens and reusable widgets in `lib/`. Deep scan 2026-06-26. All visuals use design tokens from `core/theme/app_theme.dart`.

## Screens (route targets) — `lib/screens/`

| Screen | Route | Purpose | Services used |
|---|---|---|---|
| `OnboardingScreen` | `/onboarding` | First-run walkthrough (paged); marks `onboarding_seen`, → login | `AuthService.markOnboardingSeen` |
| `LoginScreen` | `/login` | Mobile + OTP login (request → verify) | `AuthApiService.requestOtp / verifyOtp` |
| `HomeScreen` | `/home` | Homepage feed: banners, categories, sections; logout | `HomeApiService.fetchHomepage`, `AuthService.clearTokens` |
| `MenuScreen` | `/menu` | Subcategory offerings; add-to-cart; single-subcategory guard; sticky checkout bar | `MenuApiService.fetchMenu`, `CartStateService` |
| `CartScreen` | `/cart` | Review cart, change quantities, validate pricing, → checkout | `CartApiService.validateCart`, `CartStateService` |
| `CheckoutScreen` | (pushed) | Pick payment option, schedule time, place order, Razorpay | `PaymentApiService`, `OrderApiService`, `RazorpayService` |
| `ProfileScreen` | `/profile` | Account: header (avatar/name/mobile/verified), email + member-since, action rows, logout | `ProfileApiService` (mock), `AuthService` |
| `BookingsScreen` | `/bookings` | Booking history list with status chips, pull-to-refresh, empty state | `BookingApiService` (mock) |
| `SearchScreen` | `/search` | Search-as-you-type over offerings; result rows navigate to `/menu` | `SearchApiService` (mock) |
| `OffersScreen` | `/offers` | Promo/coupon cards with copy-code | `OffersApiService` (mock) |
| `PlaceholderMenuPage` | — | Stub page | — |

The first route is chosen at runtime by `_SplashDecider` in `main.dart` (onboarding → login → home).

**Bottom nav wiring:** all five `AppBottomNav` tabs are now live — each navigates via `pushReplacementNamed` (`_routes` maps index→route). The "coming soon" snackbar remains only as a defensive fallback for any unmapped index. The four tab data services (`Profile`, `Booking`, `Offers`, `Search`) return **mock** data — each file documents the one-method swap to a real endpoint (`SessionExpiredException` handling already flows through `ApiClient` once swapped).

## Shared widgets — `lib/widgets/`

| Widget | Type | Role |
|---|---|---|
| `QuickServeLogo` (+ `QuickServeLogoVariant` enum) | Stateless | Brand logo SVG, light/mono variants |
| `QuickServeWordmark` | Stateless | Brand wordmark |
| `AppLoader` | Stateless | Standard loading spinner |
| `AppErrorView` | Stateless | Standard error state (message + retry) |
| `AppBottomNav` | Stateless | Bottom navigation bar |
| `BannerCarousel` | Stateful | Home promotional banner carousel (`carousel_slider`) |
| `CategoryGrid` (+ `_SubcategorySheet`) | Stateless | Category grid; tapping opens subcategory bottom sheet |
| `SectionRow` | Stateless | Horizontal "section" row on home (e.g. Most Booked) |
| `ServiceCard` | Stateless | Offering tile (image, name, price, rating) |
| `PayBar` | Stateless | Sticky bottom pay/checkout bar |

> Note: `banner_coursel.dart` is misspelled ("coursel") — kept as-is to avoid an import break; rename with care.

## Menu content-section widgets — `lib/widgets/menu/`

Building blocks for the offering detail experience. The section widgets are selected dynamically by `ContentSection.type` (see [Data Models](./data-models.md)).

| Widget | Type | Role |
|---|---|---|
| `OfferingCard` | Stateless | Offering summary card in the menu list |
| `OfferingDetailSheet` | Stateless | Bottom sheet with full offering detail (renders content sections) |
| `AddToCartSheet` | Stateful | Choose extra/variant + quantity, add to cart |
| `StepsSection` | Stateless | "How it works" numbered steps |
| `BrandsSection` | Stateless | Supported brands |
| `TechnicianCardSection` | Stateless | Technician profile card |
| `FaqSection` | Stateless | Expandable FAQ |
| `IconListSection` | Stateless | Icon + label list (e.g. inclusions) |
| `BulletListSection` | Stateless | Bulleted list |
| `ExclusionListSection` | Stateless | "What's not included" list |

## Design system primitives — `core/theme/app_theme.dart`

| Token group | Provides |
|---|---|
| `AppColors` | Pine (brand, 50–900), Saffron (CTA), warm neutrals, status colors, semantic aliases (`primary`, `cta`, `surface`, `danger`, …) |
| `AppText` | `display`, `h1`, `h2`, `title`, `body`, `bodyMuted`, `caption`, `eyebrow`, `button`, `mono(size)` — GoogleFonts (Plus Jakarta Sans / Inter / JetBrains Mono) |
| `AppSpacing` | `xs`(4) → `xxxl`(32) |
| `AppRadius` | `sm`(10), `md`(14), `lg`(16), `xl`(26), `pill`(100) |
| `AppShadows` | `card`, `raised` |
| `buildAppTheme()` | Material 3 `ThemeData`: saffron pill `ElevatedButton`, pine `OutlinedButton`, input/card/chip/sheet/snackbar themes |

## Reuse guidance

- **New screen?** Use `AppLoader` / `AppErrorView` for async states; style only with `AppColors`/`AppText`/`AppSpacing`/`AppRadius`.
- **New offering content type?** Add a `ContentSection.type` branch and a matching `widgets/menu/*Section` widget.
- **New backend call?** Add a `*ApiService` static method following the §3.1 pattern in [Architecture](./architecture.md); prefer `AuthService.throwIfUnauthorized`.

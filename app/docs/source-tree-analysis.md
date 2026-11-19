# QuickServe — Source Tree Analysis

> Annotated tree of the application source. Generated 2026-06-26 (deep scan).

## Top level

```
quickserve-fe/
├── lib/                  # ← all Dart application code (see below)
├── assets/brand/         # logo SVGs + launcher icon PNGs (ic_full.png, ic_fg.png, *.svg)
├── android/              # Android host project (Gradle, Firebase, Razorpay pinning)
│   └── app/
│       ├── build.gradle.kts   # applicationId, Razorpay checkout 1.6.39 module pin
│       ├── google-services.json  # Firebase Android config
│       └── proguard-rules.pro
├── ios/ macos/ linux/ windows/ web/   # platform scaffolds from `flutter create`
├── test/                 # default Flutter test scaffold (no real tests yet)
├── pubspec.yaml          # dependencies (note pinned razorpay_flutter 1.4.1)
├── pubspec.lock
├── analysis_options.yaml # flutter_lints config
└── docs/                 # ← this generated documentation
```

## `lib/` — application code (the critical directory)

```
lib/
├── main.dart                     # Entry point. Firebase init, portrait lock,
│                                 #   MaterialApp + named routes, _SplashDecider
│                                 #   (onboarding/login/home routing).
├── firebase_options.dart         # Generated FlutterFire platform config.
│
├── core/                         # Cross-cutting foundations (no UI logic)
│   ├── constants/
│   │   └── api_constants.dart    # ApiConstants.baseUrl, LocationConfig (hardcoded
│   │                             #   Bangalore), RazorpayConfig.keyId (dart-define)
│   └── theme/
│       └── app_theme.dart        # DESIGN SYSTEM: AppColors, AppText, AppSpacing,
│                                 #   AppRadius, AppShadows, buildAppTheme()
│
├── models/                       # Plain DTOs (fromJson / toJson)
│   ├── home_responses.dart       # BannerItem, Offering, HomeSection, Subcategory, Category
│   ├── menu_models.dart          # MenuResponse, MenuOffering, ExtraOption,
│   │                             #   OfferingContent, ContentSection
│   ├── cart_models.dart          # CartItem (request), ValidatedCartItem, CartSummary
│   ├── payment_models.dart       # PaymentOption
│   ├── profile_models.dart       # UserProfile (+ initials helper)
│   ├── booking_models.dart       # Booking, BookingStatus (enum)
│   └── offer_models.dart         # Offer
│
├── services/                     # Service layer — one class per concern
│   ├── auth_service.dart         # Token/onboarding persistence (secure storage) + throwIfUnauthorized
│   ├── auth_api_service.dart     # POST /auth/request-otp, /auth/verify-otp
│   ├── home_api_service.dart     # GET /homepage
│   ├── menu_api_service.dart     # GET /menu
│   ├── cart_api_service.dart     # POST /cart/validate
│   ├── order_api_service.dart    # POST /orders/place (builds payload from cart summary)
│   ├── payment_api_service.dart  # GET /payments/options
│   ├── profile_api_service.dart  # MOCK profile data (swap-ready for real /me endpoint)
│   ├── booking_api_service.dart  # MOCK booking history (swap-ready for /orders)
│   ├── offers_api_service.dart   # MOCK offers/coupons (swap-ready for /offers)
│   ├── search_api_service.dart   # MOCK offering search (swap-ready for /search)
│   ├── cart_state_service.dart   # IN-MEMORY cart state (global static)
│   └── razorpay_service.dart     # Future-based wrapper over event-driven Razorpay SDK
│
├── screens/                      # Route targets (one per major page)
│   ├── onboarding_screen.dart    # First-run walkthrough → marks onboarding seen
│   ├── login_screen.dart         # Mobile + OTP login (request → verify)
│   ├── home_screen.dart          # Homepage feed (banners, categories, sections); logout
│   ├── menu_screen.dart          # Subcategory offerings; add-to-cart; single-subcategory guard
│   ├── cart_screen.dart          # Cart review + validate → checkout
│   ├── checkout_screen.dart      # Schedule + payment option + place order + Razorpay
│   ├── profile_screen.dart       # Account/profile tab (mock data via ProfileApiService)
│   ├── bookings_screen.dart      # Booking history tab (mock via BookingApiService)
│   ├── search_screen.dart        # Search tab (mock via SearchApiService)
│   ├── offers_screen.dart        # Offers/coupons tab (mock via OffersApiService)
│   └── placeholder_menu.dart     # Stub page
│
└── widgets/                      # Reusable UI
    ├── quickserve_logo.dart      # QuickServeLogo (+ variants enum), QuickServeWordmark
    ├── app_states.dart           # AppLoader, AppErrorView (standard loading/error UX)
    ├── app_bottom_nav.dart       # AppBottomNav
    ├── banner_coursel.dart       # BannerCarousel (home banners)  [sic: "coursel"]
    ├── category_grid.dart        # CategoryGrid + _SubcategorySheet
    ├── section_row.dart          # SectionRow (home "Most booked" rows)
    ├── service_card.dart         # ServiceCard (offering tile on home)
    ├── pay_bar.dart              # PayBar (sticky bottom pay/checkout bar)
    └── menu/                     # Menu-detail building blocks (content sections)
        ├── offering_card.dart            # OfferingCard
        ├── offering_detail_sheet.dart    # OfferingDetailSheet (bottom sheet)
        ├── add_to_cart_sheet.dart        # AddToCartSheet (extras + qty)
        ├── steps_section.dart            # StepsSection
        ├── brands_section.dart           # BrandsSection
        ├── technician_card_section.dart  # TechnicianCardSection
        ├── faq_section.dart              # FaqSection
        ├── icon_list_section.dart        # IconListSection
        ├── bullet_list_section.dart      # BulletListSection
        └── exclusion_list_section.dart   # ExclusionListSection
```

## Critical directories explained

| Directory | Why it matters |
|---|---|
| `lib/services/` | The integration boundary. Every backend call and the cart/auth state live here. Start here to understand behavior. |
| `lib/core/theme/` | Single source of truth for all styling. Change a token here, not in screens. |
| `lib/models/` | The shape of every backend payload. Read alongside [API Contracts](./api-contracts.md). |
| `lib/screens/` | The user-facing flow and orchestration of services. |
| `lib/widgets/menu/` | The dynamic content-section renderer for offering detail pages (driven by `ContentSection.type`). |
| `android/app/` | Holds Razorpay/Firebase native config; the deliberate dependency pins live here and in `pubspec.yaml`. |

## Entry point

`lib/main.dart` → `main()`:
1. `WidgetsFlutterBinding.ensureInitialized()`
2. Lock to portrait orientation.
3. `Firebase.initializeApp(...)`.
4. `runApp(MyApp())` → `MaterialApp` with named routes (`/onboarding`, `/login`, `/home`, `/menu`, `/cart`) and `_SplashDecider` as the initial home that decides the first route.

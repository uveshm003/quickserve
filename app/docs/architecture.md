# QuickServe — Architecture

> Flutter mobile app · layered, service-oriented · deep scan on 2026-06-26.

## 1. Executive summary

QuickServe is a single-module Flutter app organized into clear horizontal layers. There is **no reactive state-management framework** — screens manage their own state with `setState`, shared cart state is a global static class, and persistence is limited to auth tokens in secure storage. All backend interaction is funneled through one API service per resource. This keeps the app simple and easy to trace: a screen calls a service, the service talks to the backend with the JWT, JSON is parsed into a model, and the screen rebuilds.

## 2. Layers

```
┌──────────────────────────────────────────────────────────────┐
│  Presentation        screens/ (route targets) + widgets/      │
│                      Stateful/Stateless, setState only        │
├──────────────────────────────────────────────────────────────┤
│  App-state           CartStateService (in-memory static)      │
│                      AuthService (token persistence)          │
├──────────────────────────────────────────────────────────────┤
│  Service / data      *ApiService (http + JWT + JSON→model)    │
│                      RazorpayService (payment SDK wrapper)    │
├──────────────────────────────────────────────────────────────┤
│  Models              plain DTO classes with fromJson/toJson   │
├──────────────────────────────────────────────────────────────┤
│  Core                theme (design system) + constants        │
└──────────────────────────────────────────────────────────────┘
        ↓ http (REST + Bearer JWT)        ↓ Razorpay SDK
   QuickServe backend (Railway)        Razorpay checkout
```

| Layer | Location | Responsibility |
|---|---|---|
| Presentation | `lib/screens/`, `lib/widgets/` | Render UI, capture input, call services, `setState` on result |
| App-state | `lib/services/cart_state_service.dart`, `lib/services/auth_service.dart` | Hold cart in memory; persist/clear tokens & onboarding flag |
| Service/data | `lib/services/*_api_service.dart`, `razorpay_service.dart` | One service per backend resource; HTTP + auth header + JSON mapping |
| Models | `lib/models/` | Immutable-ish DTOs with `fromJson` (and `toJson` where sent) |
| Core | `lib/core/theme/`, `lib/core/constants/` | Design tokens + base URL / location / Razorpay config |

## 3. Architectural patterns & conventions

### 3.1 Central `ApiClient` + thin static services
All HTTP goes through one client: **`lib/core/network/api_client.dart`** (`ApiClient.instance`). The API services (`HomeApiService.fetchHomepage`, `MenuApiService.fetchMenu`, `CartApiService.validateCart`, `OrderApiService.placeOrder`, `PaymentApiService.getPaymentOptions`, `AuthApiService.requestOtp/verifyOtp`) are still `static`-method classes, but each is now only a few lines: call the client, then map JSON into a model.

**`ApiClient`** owns transport and auth:
- `get(path, {query, auth = true})` / `post(path, {query, body, auth = true})` → returns `ApiResponse{ statusCode, body }` (decoded JSON; **not** auto-unwrapped — endpoints differ).
- Builds the URI from `ApiConstants.baseUrl`; sets `Content-Type: application/json`.
- When `auth: true`: reads the token from `AuthService`; a **missing token or a 401/403 clears tokens and throws `SessionExpiredException`** — one place, every authed endpoint. `auth: false` (the `/auth/*` endpoints) skips this entirely.

**`ApiResponse.unwrapData({fallback})`** handles the standard envelope: returns `body['data']` when `statusCode == 200 && success == true`, else throws `ApiException(message ?? fallback)`. Used only by envelope endpoints (home/menu/cart). Non-envelope endpoints read `res.body` directly.

**Typed exceptions** live in `lib/core/network/api_exception.dart`: `ApiException` (clean `toString()`, no `Exception:` prefix) and `SessionExpiredException`. Screens catch `on SessionExpiredException` to route to `/login` — replacing the old brittle `e.toString().contains('Session expired')` string match.

> **Backend envelope convention:** most responses are `{ "success": bool, "message": string, "data": {...} }`. Exceptions the client deliberately does **not** unwrap: `payments/options` returns `{ "options": [...] }` (no envelope, success on `200` only), `orders/place` is accepted on `200/201` when `data['success'] != false`, and `auth/request-otp` returns the whole envelope.

### 3.2 Auth & session
- Tokens live in `flutter_secure_storage` under keys `access_token`, `refresh_token`; onboarding completion under `onboarding_seen`.
- `AuthService` is the token store / gatekeeper: `saveTokens`, `getAccessToken`, `getRefreshToken`, `isLoggedIn`, `clearTokens`. `ApiClient` reads tokens from `AuthService`; on expiry it clears them and throws `SessionExpiredException`.
- A `401` or `403` makes `ApiClient` refresh the tokens once and repeat the request. Requests that fail together share one refresh. Only a refused refresh ends the session; being offline does not.
- Routing decision happens once at startup in `SplashScreen` (`lib/main.dart`): onboarding → login → home.

### 3.3 Cart state (in-memory, global)
`CartStateService` holds `static final List<CartItem> items`, `currentSubcategoryId`, and the validated `CartSummary?`. Rules enforced here:
- **Single-subcategory cart:** `canAddToSubcategory()` blocks mixing offerings from different subcategories; the Menu screen prompts to clear the cart first.
- Quantity mutation (`addItem`, `increase/decreaseQuantity`, `deleteItem`) auto-resets `currentSubcategoryId` and `summary` when the cart empties.
- **Not persisted** — app restart loses the cart. Validation (`CartApiService.validateCart`) returns server-authoritative pricing stored back into `summary`, which `OrderApiService.placeOrder` then requires.

### 3.4 Payment flow
`checkout_screen.dart` orchestrates:
1. `PaymentApiService.getPaymentOptions()` → list of enabled methods.
2. `OrderApiService.placeOrder(summary, scheduledTime, paymentMethod, autoAssign)` → creates the order. After a cancelled payment, trying again with the same choices pays for that order instead of placing another.
3. For online payment, `RazorpayService.open(...)` launches the checkout sheet and returns a `Future<RazorpayResult>`. `RazorpayService` is a thin `Completer`-based wrapper over the event-driven SDK (`EVENT_PAYMENT_SUCCESS/ERROR/EXTERNAL_WALLET`), constructed once and `dispose()`d after.
- Amounts passed to Razorpay are in **paise** (`amountPaise`); theme color `#00566B` is set on the sheet.

### 3.5 Design system (single source of truth)
`core/theme/app_theme.dart` defines `AppColors` (petrol for the header and the next step, marigold only for a visit under way, plus status colours), `AppSpacing`, `AppRadius`, `AppLayout`, `AppText` (Anek Latin, a bundled variable font) and `buildAppTheme()`, which wires the Material 3 themes for buttons, inputs, lists, dialogs, sheets and snackbars. Pages are full-width white panels with rows, not cards. Prices sit in the right-hand column. **Screens must use these tokens, not raw values.**

## 4. Request lifecycle (example: load homepage)

```
HomeScreen.initState
  → HomeApiService.fetchHomepage(city, pincode)
      → AuthService.getAccessToken()              (secure storage)
      → http.get /homepage?city=&pincode=  + Bearer token
      → 401? AuthService.clearTokens() + throw "Session expired"
      → 200 && success? return data['data']
  → parse into BannerItem/HomeSection/Category models
  → setState → render (AppLoader → content | AppErrorView)
```

Loading/empty/error UX is standardized through `widgets/app_states.dart` (`AppLoader`, `AppErrorView`).

## 5. Data architecture

No local database. Data is fetched per-screen and held in widget state; the only cross-screen shared state is the cart (in memory) and tokens (secure storage). Firebase is initialized at startup (`Firebase.initializeApp`) — `firebase_database` is a dependency but no Realtime Database reads/writes were found in `lib/` during the scan (likely reserved for future use such as order tracking/notifications). See [Data Models](./data-models.md).

## 6. Cross-cutting concerns

| Concern | Approach |
|---|---|
| Error handling | Services throw `Exception(message)`; screens catch and show `AppErrorView`/snackbars |
| Auth expiry | Centralized in `ApiClient`: missing token / 401 / 403 → clear tokens → throw `SessionExpiredException`; screens catch it and route to `/login` |
| Config | `ApiConstants.baseUrl`, `LocationConfig` (hardcoded Bangalore/560001/Marathahalli), `RazorpayConfig.keyId` (dart-define) |
| Theming | Global tokens in `app_theme.dart` |
| Money | API fields are integer **rupees** (UI shows `₹{value}` directly). Razorpay is converted to paise via `finalAmount * 100` in `checkout_screen.dart`. Always integer, never floats. |
| Localization | None (English only) |

## 7. Known gaps / tech-debt observed

- ~~**Auth-guard inconsistency:** some services use `throwIfUnauthorized`, others inline the `401` check.~~ **Resolved** — all auth handling is centralized in `ApiClient` (401/403 + null-token → `SessionExpiredException`). A latent bug is also fixed: a null token used to throw a generic message that never routed to login.
- ~~**No token refresh.**~~ **Resolved** in `ApiClient`.
- **Hardcoded location:** `LocationConfig` (city/pincode/area) is fixed to Bangalore — flagged in code as "wire to a real location picker later."
- **Default Android applicationId** is still `com.example.quick_serve_flutter` — must change before any store release.
- **No automated tests** beyond the default `test/` scaffold; no CI pipeline detected.
- **Cart not persisted** — acceptable for now, but a force-quit mid-flow loses the cart.

## 8. Testing strategy (current state)

Only the Flutter default `test/` directory exists; no meaningful unit/widget/integration tests were found. Test file convention for this stack is `*_test.dart`. See the [Development Guide](./development-guide.md) for recommended first tests (service JSON mapping, `CartStateService` logic).

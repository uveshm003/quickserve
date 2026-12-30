# QuickServe — Data Models

> Dart DTOs in `lib/models/` plus the in-memory cart state. No local database; these are API payload shapes and runtime state. Deep scan 2026-06-26.

**Conventions**
- All money fields are **integer rupees** (whole ₹; UI renders them directly as `₹{value}`). The **only** place paise appears is the Razorpay call, where `checkout_screen.dart` converts `finalAmount * 100`. Money is always integer — never floats.
- `fromJson` factories default missing values (`?? ''`, `?? 0`) — the client is defensive about partial payloads.
- Most models are read-only DTOs; only `CartItem` is sent to the server (`toJson`).

---

## Home feed — `models/home_responses.dart`

### `BannerItem`
`id, imageUrl, title, subtitle, ctaLabel (default "Book Now"), navigateType, navigateValue, displayOrder` — one row in the banner panel on Home; `navigateType`/`navigateValue` drive its CTA destination.

### `Offering`
`offeringId, name, imageUrl, displayPrice (rupees), rating (double), bookingLabel, subcategoryId` — a service tile shown inside a home section; `subcategoryId` links into the menu.

### `HomeSection`
`id, title, subtitle, displayOrder, offerings: List<Offering>` — a titled row on the homepage (e.g. "Most Booked").

### `Subcategory`
`id, name, imageUrl, sortOrder`.

### `Category`
`id, name, imageUrl, sortOrder, subcategories: List<Subcategory>` — top-level grouping in the category grid.

---

## Menu — `models/menu_models.dart`

### `MenuResponse`
`subcategoryId, offerings: List<MenuOffering>` — payload of `GET /menu`.

### `MenuOffering`
`id, name, description, imageUrl, rating, bookingCount, bookingLabel, extras: List<ExtraOption>, offeringContent: OfferingContent`.

### `ExtraOption`
`label, priceId, price (rupees), duration` — a selectable variant/add-on. `priceId` becomes `extraId` in the cart and `priceId` in the order payload.

### `OfferingContent` → `ContentSection`
`OfferingContent.sections: List<ContentSection>`. Each `ContentSection { type, title, items (dynamic), disclaimer? }`. **`type` is a discriminator** that selects the renderer in `widgets/menu/`:

| `type` (content) | Renderer widget |
|---|---|
| steps | `StepsSection` |
| brands | `BrandsSection` |
| faq | `FaqSection` |
| icon list | `IconListSection` |
| bullet list | `BulletListSection` |
| exclusions | `ExclusionListSection` |
| technician | `TechnicianCardSection` |

> `items` is intentionally `dynamic` because its shape varies per section type.

---

## Cart — `models/cart_models.dart`

### `CartItem` (request DTO — has `toJson`)
`offeringId, offeringName, offeringExtraLabel, extraId, quantity (mutable)` — what the client sends to `/cart/validate`. The only model serialized **to** the server.

### `ValidatedCartItem` (response)
`offeringId, offeringName, offeringExtraLabel, extraId, quantity, unitPrice, totalPrice, tax, finalPrice` — server-priced line item.

### `CartSummary` (response)
`items: List<ValidatedCartItem>, itemTotal, totalTax, finalAmount` — server-authoritative cart total; stored in `CartStateService.summary` and consumed by `/orders/place`.

---

## Payment — `models/payment_models.dart`

### `PaymentOption`
`code, displayName, enabled` — one selectable payment method from `GET /payments/options`.

---

## Runtime state (not a DTO) — `services/cart_state_service.dart`

`CartStateService` is global in-memory state, **not persisted**:

| Field | Type | Meaning |
|---|---|---|
| `items` | `static final List<CartItem>` | Current cart lines |
| `currentSubcategoryId` | `static String?` | Enforces single-subcategory cart |
| `summary` | `static CartSummary?` | Latest server validation result |

Behavioral invariants: cart may only contain items from one subcategory (`canAddToSubcategory`); emptying the cart resets `currentSubcategoryId` and `summary`; `itemCount()` sums quantities.

## Persisted state — `services/auth_service.dart` (secure storage)

| Key | Meaning |
|---|---|
| `access_token` | JWT sent as `Bearer` on every authenticated call |
| `refresh_token` | Stored after login; **not yet used** |
| `onboarding_seen` | `"true"` once the first-run walkthrough completes |

## Entity relationships

```
Category 1──* Subcategory 1──* MenuOffering 1──* ExtraOption
                                     │
                                     └──1 OfferingContent 1──* ContentSection

MenuOffering + ExtraOption ──(add to cart)──> CartItem
CartItem[] ──(/cart/validate)──> CartSummary ──* ValidatedCartItem
CartSummary ──(/orders/place)──> Order  ──(online)──> Razorpay (RazorpayResult)
```

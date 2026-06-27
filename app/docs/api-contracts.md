# QuickServe — API Contracts

> The backend endpoints **consumed** by this Flutter client. Reconstructed from `lib/services/*` and `lib/models/*` (deep scan, 2026-06-26). This is the client's view; the backend is the source of truth.

## Base

| | |
|---|---|
| Base URL | `https://quickserve-production-43d8.up.railway.app/api/v1` (`ApiConstants.baseUrl`) |
| Auth | `Authorization: Bearer <accessToken>` on all endpoints **except** `/auth/*` |
| Content type | `application/json` |
| Success envelope | `{ "success": true, "message": "...", "data": {...} }` (most endpoints) |
| Error handling (client) | Non-success → `throw Exception(data['message'] ?? '<fallback>')`. `401` (and `403` on some) → clear tokens, throw `"Session expired. Please login again."` → UI routes to `/login`. |
| Location params | `city` / `pincode` from `LocationConfig` (hardcoded `Bangalore` / `560001`) |
| Money | API fields are integer **rupees** (UI shows `₹{value}` directly). Razorpay's `amount` is paise — converted client-side via `finalAmount * 100`. |

---

## 1. `POST /auth/request-otp`
Request an OTP for a mobile number. **No auth.** — `AuthApiService.requestOtp`

**Request body**
```json
{ "mobileNumber": "9876543210" }
```
**Success (200)** — returns the raw envelope (`data['success'] == true`).

---

## 2. `POST /auth/verify-otp`
Verify OTP and obtain tokens. **No auth.** — `AuthApiService.verifyOtp`

**Request body**
```json
{ "mobileNumber": "9876543210", "otp": "123456" }
```
**Success (200)**
```json
{ "success": true, "data": { "accessToken": "<jwt>", "refreshToken": "<jwt>" } }
```
Client stores both via `AuthService.saveTokens`. (Refresh token stored but not yet used.)

---

## 3. `GET /homepage?city={city}&pincode={pincode}`
Homepage feed. **Auth required.** — `HomeApiService.fetchHomepage`

**Success (200)** → `data` contains banners, categories (with subcategories), and sections. Parsed into `BannerItem`, `Category`/`Subcategory`, `HomeSection`/`Offering` (see [Data Models](./data-models.md)). Shape (inferred):
```json
{ "success": true, "data": {
    "banners":   [ { "id","imageUrl","title","subtitle","ctaLabel","navigateType","navigateValue","displayOrder" } ],
    "categories":[ { "id","name","imageUrl","sortOrder","subcategories":[ {"id","name","imageUrl","sortOrder"} ] } ],
    "sections":  [ { "id","title","subtitle","displayOrder","offerings":[ {"offeringId","name","imageUrl","displayPrice","rating","bookingLabel","subcategoryId"} ] } ]
} }
```
> Auth-guard here is an **inline `401` check** (not `throwIfUnauthorized`).

---

## 4. `GET /menu?subcategoryId={id}`
Offerings + rich content for a subcategory. **Auth required.** — `MenuApiService.fetchMenu`

**Success (200)** → `data` parsed into `MenuResponse` → `MenuOffering[]`, each with `extras` (`ExtraOption[]`) and `offeringContent.sections` (`ContentSection[]`). `ContentSection.type` drives which `widgets/menu/*` renderer is used (steps, brands, faq, icon-list, bullet-list, exclusion-list, technician-card).
> Auth-guard here is also an **inline `401` check**.

---

## 5. `POST /cart/validate?city={city}&pincode={pincode}`
Server-authoritative pricing for the cart. **Auth required.** — `CartApiService.validateCart`

**Request body** — array of `CartItem.toJson()`:
```json
[ { "offeringId":"...", "offeringName":"...", "offeringExtraLabel":"...", "extraId":"...", "quantity":1 } ]
```
**Success (200)** → `CartSummary`:
```json
{ "success": true, "data": {
    "items": [ { "offeringId","offeringName","offeringExtraLabel","extraId","quantity",
                 "unitPrice","totalPrice","tax","finalPrice" } ],
    "itemTotal": 0, "totalTax": 0, "finalAmount": 0
} }
```
Stored in `CartStateService.summary` and required by order placement.

---

## 6. `GET /payments/options`
Available payment methods. **Auth required.** — `PaymentApiService.getPaymentOptions`

**Success (200)** — ⚠️ **no `success`/`data` envelope**:
```json
{ "options": [ { "code": "razorpay", "displayName": "Pay Online", "enabled": true },
               { "code": "cod",      "displayName": "Cash on Delivery", "enabled": true } ] }
```
Client only checks `statusCode == 200`. Parsed into `PaymentOption[]`.

---

## 7. `POST /orders/place`
Place an order from the validated cart. **Auth required.** — `OrderApiService.placeOrder`

Requires `CartStateService.summary` (validated) and `currentSubcategoryId`.

**Request body**
```json
{
  "pincode": "560001",
  "city": "Bangalore",
  "items": [ {
    "subcategoryId","offeringId","priceId","label","quantity",
    "unitPrice","totalPrice","tax","finalPrice"
  } ],
  "finalAmount": 0,
  "scheduledTime": "2026-06-27T10:30:00",
  "paymentMethod": "razorpay" | "cod",
  "autoAssign": true
}
```
- `scheduledTime` is local datetime formatted `YYYY-MM-DDTHH:mm:ss` (no timezone) by `_formatDateTime`.
- `priceId` maps to the offering's `extraId`.

**Success** — accepted on `200` **or** `201` when `data['success'] != false`; returns the raw response map (expected to contain Razorpay order details for online payment).

---

## External: Razorpay checkout (not a backend REST call)
`RazorpayService.open(...)` launches the native Razorpay sheet with `{ key, amount(paise), currency:"INR", name:"QuickServe", order_id, theme:#137E5E, prefill }`. The `amountPaise` comes from the backend `/orders/place` response (`amount`/`amountPayable`/`razorpayAmount`), falling back to **`summary.finalAmount * 100`** — i.e. the rupee total converted to paise, since Razorpay requires the smallest currency unit. and resolves a `RazorpayResult { success, paymentId, orderId, signature, walletName, error }`. On success the `paymentId`/`orderId`/`signature` are intended to be sent back to the backend for verification.

## Endpoint summary

| Method | Path | Auth | Service | Returns |
|---|---|---|---|---|
| POST | `/auth/request-otp` | no | `AuthApiService.requestOtp` | envelope |
| POST | `/auth/verify-otp` | no | `AuthApiService.verifyOtp` | accessToken + refreshToken |
| GET | `/homepage` | yes | `HomeApiService.fetchHomepage` | banners/categories/sections |
| GET | `/menu` | yes | `MenuApiService.fetchMenu` | `MenuResponse` |
| POST | `/cart/validate` | yes | `CartApiService.validateCart` | `CartSummary` |
| GET | `/payments/options` | yes | `PaymentApiService.getPaymentOptions` | `PaymentOption[]` (no envelope) |
| POST | `/orders/place` | yes | `OrderApiService.placeOrder` | order/payment data |

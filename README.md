# QuickServe

[![Backend](https://github.com/uveshm003/quickserve/actions/workflows/backend.yml/badge.svg)](https://github.com/uveshm003/quickserve/actions/workflows/backend.yml)
[![App](https://github.com/uveshm003/quickserve/actions/workflows/app.yml/badge.svg)](https://github.com/uveshm003/quickserve/actions/workflows/app.yml)

A two-sided home-services marketplace. Customers book services like cleaning and repairs in a Flutter app. A Spring Boot API prices the cart on the server, takes payment through Razorpay, and dispatches each paid order to service partners through a queue.

| Booking a service | Choose a package | Choose a time | Confirmation |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/demo.webp" width="190" alt="Booking a home cleaning, from the service list to the confirmation"> | <img src="docs/screenshots/package.webp" width="190" alt="Choosing a package for a home cleaning"> | <img src="docs/screenshots/time.webp" width="190" alt="Choosing the day and the hour of the visit, with the total below"> | <img src="docs/screenshots/confirmed.webp" width="190" alt="The booking is confirmed, with the date and time of the visit"> |

The customer app, recorded with sample data.

## Repository layout

| Path | What it is | Stack |
| --- | --- | --- |
| [`app/`](app) | Customer app: onboarding, OTP login, home feed, service menus, cart, checkout, bookings, offers, search and profile. | Flutter · Dart · Razorpay · Firebase |
| [`backend/`](backend) | REST API under `/api/v1`: OTP auth with JWT, homepage and menu feeds, cart validation, orders, payments and partner dispatch. | Java 21 · Spring Boot 3.2 · MySQL · Redis · AWS SQS · Firebase Admin |
| [`.github/workflows/`](.github/workflows) | CI for each project. A workflow runs only when its own folder changes. | GitHub Actions |

## How it fits together

```mermaid
flowchart LR
    App["Flutter app"] -- "REST + JWT" --> API["Spring Boot API"]
    App -- "checkout" --> RZP["Razorpay"]
    RZP -- "payment webhook" --> API
    API --> DB[("MySQL")]
    API --> Cache[("Redis cache")]
    API -- "dispatch paid orders" --> SQS[["AWS SQS"]]
    API -- "live order and partner status" --> FB[("Firebase Realtime DB")]
```

1. **Sign in.** The app requests an OTP for a mobile number and exchanges it for a JWT access and refresh token pair.
2. **Browse.** The homepage feed and service menus are built from MySQL and cached in Redis, with event-driven cache invalidation.
3. **Cart and checkout.** The app sends the cart to `/cart/validate`, so prices always come from the server. Placing an order creates a Razorpay order, or a cash-on-delivery order.
4. **Payment.** Razorpay calls the webhook, the API verifies the signature, marks the order paid and pushes it to the SQS dispatch queue.
5. **Dispatch.** Partners respond to jobs, the customer picks a partner, and each status change is written to Firebase for real-time updates.

## Getting started

You need JDK 21, Maven, MySQL 8, Docker (for Redis) and Flutter (Dart `^3.11`).

```bash
# 1. Backend
cd backend
cp .env.example .env          # fill in DB_PASSWORD, JWT_SECRET, Razorpay and Firebase values
docker compose up -d          # Redis on localhost:6380
mvn spring-boot:run           # API on http://localhost:8081/api/v1

# 2. App (in another terminal)
cd app
flutter pub get
flutter run --dart-define=RAZORPAY_KEY_ID=rzp_test_xxx
```

The app talks to the hosted API by default. To use your local backend from the Android emulator, add `--dart-define=API_BASE_URL=http://10.0.2.2:8081/api/v1`. See [`backend/README.md`](backend/README.md) and [`app/README.md`](app/README.md) for details.

## Known gaps

- Bookings, offers, the profile and saved payment methods show sample data in the app. A new order is added to Bookings until the app restarts.
- OTPs are not sent by SMS yet. In development, the OTP is returned in the `request-otp` response message.
- `/payments/webhook` is not on the security allow-list, so outside the `dev` profile Razorpay's webhook calls are rejected with 401.
- The backend has no automated tests yet. The app has 97 unit and widget tests.

## Team
<!---
Built by Roshan Nagari ([@Roshfn](https://github.com/Roshfn)), Nilesh ([@nilesh23041999](https://github.com/nilesh23041999)) and Uvesh Menpur ([@uveshm003](https://github.com/uveshm003)).
-->

This repository combines two previously separate repositories, `quickserve-fe` (the app) and `QuickServe` (the backend), and keeps the full commit history of both under `app/` and `backend/`. The team shared machines while building it, so the author on a commit doesn't always match who wrote the code.

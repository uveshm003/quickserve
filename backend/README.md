# QuickServe backend

Spring Boot 3.2 REST API for QuickServe, on Java 21. It is organised in layers: `presentation` (controllers), `application` (use cases and DTOs), `domain` (entities and ports) and `infrastructure` (JPA, Redis cache, Razorpay, SQS, Firebase and security adapters).

## Run it locally

1. Start MySQL 8 and create a user, or use `root`. The database is created on first run.
2. Start Redis:
   ```bash
   docker compose up -d   # publishes Redis on localhost:6380
   ```
3. Configure secrets:
   ```bash
   cp .env.example .env
   ```
   Fill in at least `DB_PASSWORD` and `JWT_SECRET` (32+ characters, for example `openssl rand -base64 48`). For payments and dispatch, also set the Razorpay keys and `FIREBASE_CREDENTIALS_PATH`, which points to a service-account JSON file kept outside the repo.
4. Run:
   ```bash
   mvn spring-boot:run
   ```
   The API listens on port `8081` (override with `PORT`).

`.env` is loaded automatically from the working directory and is gitignored. Real environment variables take precedence, which is how a hosted deployment should provide them.

## Configuration

| Variable | Purpose |
| --- | --- |
| `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` | MySQL connection |
| `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD` | Redis cache |
| `JWT_SECRET` | HMAC signing key for access and refresh tokens (required) |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET` | Razorpay orders and webhook signature checks |
| `FIREBASE_CREDENTIALS_PATH`, `FIREBASE_DATABASE_URL` | Firebase Admin, for real-time order status. With no path set, Google application default credentials are used. |
| `SQS_DISPATCH_QUEUE_URL` | AWS SQS queue for paid orders. AWS credentials come from the standard AWS provider chain. |
| `PORT` | HTTP port (default `8081`) |

## Endpoints

All under `/api/v1`. Everything except the three auth endpoints and the Razorpay webhook needs `Authorization: Bearer <access token>`. The webhook is checked by its `X-Razorpay-Signature` instead, and every call is refused while `RAZORPAY_WEBHOOK_SECRET` is empty.

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/auth/request-otp` | Send an OTP to a mobile number |
| `POST` | `/auth/verify-otp` | Exchange the OTP for access and refresh tokens |
| `POST` | `/auth/refresh` | Get a new access token |
| `GET` | `/homepage` | Homepage feed: banners and sections |
| `GET` | `/menu` | Service menu for a subcategory |
| `POST` | `/cart/validate` | Price and validate a cart on the server |
| `GET` | `/payments/options` | Available payment methods |
| `POST` | `/orders/place` | Place an order (Razorpay or cash on delivery) |
| `POST` | `/orders/{orderId}/cancel` | Cancel an order |
| `POST` | `/orders/select-partner` | Customer picks a partner for an order |
| `POST` | `/partners/jobs/respond` | Partner accepts or declines a job |
| `POST` | `/payments/webhook` | Razorpay webhook |

`payments.html` is a small test page for trying Razorpay checkout against a local backend.

## Build

```bash
mvn -B verify
```

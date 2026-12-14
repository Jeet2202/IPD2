# 1. Architecture

## Components

| Component | Tech | Default port | Notes |
|-----------|------|--------------|-------|
| Backend API | FastAPI, Uvicorn, Beanie ODM, Pydantic v2 | 8000 | `app.main:app`. REST under `/api/v1`, Socket.IO mounted at `/socket.io`. |
| Database | MongoDB (Atlas) | — | DB name from `MONGODB_DATABASE` (dev: `ally`). |
| Mobile app | Flutter (Dart) | — | Folder `oops/`. One app, customer + worker. |
| Admin panel | React + Vite | 5173 | Folder `admin/`. |
| AI service | FastAPI | see its README | Folder `ai-service/`. Used by the app's AI assistant and the admin AI widget. |
| Push | Firebase Cloud Messaging | — | Needs `FIREBASE_CREDENTIALS_PATH`; **not configured in dev**. |
| Payments | Razorpay | — | Keys `RAZORPAY_*`. See `documentation.md`. |
| Email | Brevo REST API | 443 (HTTPS) | `backend/app/email/provider.py`. Needs `BREVO_API_KEY`, `SENDER_EMAIL`. |

Health check: `GET /health`. Swagger UI: `/docs` and `/redoc` (disabled when
`ENVIRONMENT=production`).

## Backend layout (`backend/app/`)

Feature modules, each usually has `models.py` (Beanie documents), `schemas.py`
(Pydantic), `service.py` (business logic), `repository.py`, `router.py`.

| Module | Responsibility |
|--------|----------------|
| `auth/` | Register, login, JWT, sessions, forgot/reset password, role dependencies (`CustomerDep`, `AdminUserDep`, ...). |
| `otp/` | OTP generation, hashing, verification, resend cooldown. |
| `email/` | Brevo email provider and email templates. |
| `customer/`, `worker/` | Profiles, worker dashboard, availability, location. |
| `address/` | Customer addresses (with lat/long). |
| `category/`, `service/`, `home/` | Service catalogue and the aggregated home payload. |
| `booking/` | Booking model, lifecycle (`config.py`), status updates, timeline, chat messages, cancellation. |
| `marketplace/` | Worker-facing job feed, eligibility rules, recommendation scoring. |
| `application/` | Worker applications to bookings; customer picks an applicant. |
| `quotation/` | Worker quotations; customer accept / reject; quotation history. |
| `inspection/`, `service_request/` | Inspection-visit flow (flat fee) and custom service requests. |
| `review/`, `reviews/` | Customer reviews of workers; rating metrics. |
| `notifications/` | In-app notifications, FCM, templates, preferences, `worker_events.py`. |
| `payments/` | Razorpay order / verify / webhook / refund. |
| `tracking/`, `sockets/` | Worker location, Socket.IO rooms and events (chat, live status). |
| `admin/` | Admin REST API (dashboard, workers, customers, jobs, verifications, settings). |
| `verification/`, `trust/`, `fraud/`, `moderation/`, `privacy/`, `security_center/` | Worker verification, trust scores, fraud signals, reports/disputes, GDPR-style privacy, device/session security. |
| `engagement/`, `referral/`, `support/` | Saved searches, rewards/referrals, help centre and tickets. |
| `core/` | `config.py` (Settings), exceptions, shared dependencies. |
| `middleware/` | CORS, trusted hosts, gzip, request logging, security headers. |
| `utils/enums.py` | Shared enums: roles, booking/application/quotation status, etc. |

Router assembly: `backend/app/api/v1/router.py` includes every module router
under `/api/v1`.

## Data model essentials

MongoDB collections (non-exhaustive): `users`, `customer_profiles`,
`worker_profiles`, `addresses`, `bookings`, `job_applications`, `quotations`,
`quotation_history`, `reviews`, `notifications`, `otps`, `refresh_tokens`,
`auth_audit_logs`, `services`, `service_categories`, `worker_verifications`.

- IDs are MongoDB ObjectIds exposed as strings in JSON.
- **Beware ObjectId vs string comparisons.** `CurrentUser.id` (from
  `app/core/dependencies.py`) is a *string*; `booking.customer_id` is an
  `ObjectId`. Compare with `str(a) == str(b)`. This exact bug caused customers
  to be refused access to their own applicants (fixed).
- `Booking` embeds a `service_snapshot`, `address_snapshot` and a `timeline`
  list of events.

## Roles

`UserRole`: `customer`, `worker`, `admin`.

- `CustomerDep` — customer (and admin in some deps).
- Worker endpoints use a worker dependency; a customer token gets **403**.
- Admin endpoints use `AdminUserDep` (`app/auth/dependencies.py`) which now
  requires a real admin token in **every** environment.

## Two parallel "worker verification" models

There is `app/verification/models.py::WorkerVerification` (core, document
based, field `status`) and `app/admin/models.py::WorkerVerification` (admin
moderation, field `verification_status`). The admin router imports them as
`CoreWorkerVerification` and `AdminWorkerVerification`. Do not mix them up.

## Request flow

`Flutter/React` → HTTP → middleware (CORS, request-id logging) → router →
auth dependency (JWT → `User`) → service (business rules, raises
`AppException` subclasses) → repository/Beanie → MongoDB. Errors become
`{"success": false, "error_code": "...", "message": "...", "details": [...],
"request_id": "..."}` via `core/exception_handlers`.

# 10. Known issues and gaps

Status as of **2026-12-14** (after PRs #1, #3, #4, #5, #6 merged to `main`).
Check `git log` / open PRs before assuming something here is still open.

## Must-configure before real users

| Issue | Detail |
|-------|--------|
| **OTP emails are not delivered** | `SMTP_USERNAME` / `SMTP_PASSWORD` are not set in the dev `.env`. Signup and forgot-password return success but nobody gets the OTP; unverified users cannot log in. See [05-auth-otp-email.md](05-auth-otp-email.md). |
| **Push notifications are off** | `FIREBASE_CREDENTIALS_PATH` unset → only the in-app notification list works. |
| **Release APK cannot use `http://`** | Only the debug manifest allows cleartext. Production needs an HTTPS backend. Release build is also signed with the *debug* key (`android/app/build.gradle.kts`). |
| **Demo data ON by default** | `DEMO_DATA=true`: ratings and wallet/earnings numbers are samples. |
| **Backend must be hosted** | Phones talk to a developer machine over LAN; there is no deployed backend in this repo's docs. |

## Functional gaps

1. **Cancelled bookings leave workers' applications `pending`.**
   `booking/service.py::cancel_booking` does not reject/withdraw
   applications, so those workers still show a pending application and the
   scheduling-conflict check (`SCHEDULING_CONFLICT`) blocks them from applying
   to another job in the same time slot. Fix idea: on cancel, set pending
   applications to `rejected`/`withdrawn`.
2. **Customer-side notifications are mostly unimplemented.** `BOOKING_ACCEPTED`,
   `BOOKING_ASSIGNED`, `BOOKING_COMPLETED`, `WORKER_ARRIVING`, `WORKER_REACHED`
   are defined but never fired. See [06-notifications.md](06-notifications.md).
3. **Forgot-password gives no feedback when throttled.** Within the 60 s
   cooldown (or after 3 resends) the email is silently skipped and the UI still
   says "sent". The earlier OTP stays valid for 5 minutes. A countdown/message
   in the app would help.
4. **Auto-confirmation after 24 h** (`AUTO_CONFIRMATION_DELAY_HOURS`) is in
   config; verify a scheduler actually uses it before documenting it as a feature.
5. **Admin accounts have no seeding/documentation.** After the admin-auth fix
   you need a real admin user to use the panel.
6. **Notification errors write `notif_errors.txt` into the process working
   directory** (`NotificationService._process_single_notification`). Harmless
   but untidy; prefer logging only.

## Code-quality traps

- **Two `CustomerDep` definitions** (`app/core/dependencies.py` returns
  `CurrentUser` with a *string* id; `app/auth/dependencies.py` returns the `User`
  document). Services typed as `User` may receive `CurrentUser`. Compare ids
  with `str()`.
- **Two `WorkerVerification` models** (core and admin). Alias them on import.
- Beanie expressions can't be OR-ed with `|`; use `beanie.operators.Or/In`.
- `sockets/middleware.py` allows an unauthenticated "dev_user" socket when
  `JWT_SECRET_KEY` is unset in non-production. Do not rely on it; consider
  removing.
- Route prefixes `/customer/worker/...` and `/customer/customer/...` are
  deliberate (see [04-api-guide.md](04-api-guide.md)).

## Tests

- 2 pre-existing failing unit tests (mock problems) and 5 collection errors from
  live-server scripts living under `tests/`. See [09-testing.md](09-testing.md).
- `pytest-asyncio` is required but missing from `requirements.txt`.
- No automated test covers `CurrentUser` (string id) ownership checks.

## Shared dev data you will bump into

- Services named `Service Item 02`..`07` and `Inactive Service Item` are seed
  test data (one was renamed to "Basic Home Maintenance"); "Test Category
  Booking" is a test category.
- `[E2E TEST]` bookings and one throw-away `@example.com` customer were left in
  the dev DB by past test runs.

## UI

- `flutter analyze` reports known warnings in `lib/app/routes/app_router.dart`
  (unused imports, unreachable switch cases) and deprecated `withOpacity`
  infos in onboarding screens.

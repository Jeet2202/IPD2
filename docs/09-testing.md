# 9. Testing

## 9.1 Backend unit tests (pytest)

```bash
cd backend
pip install pytest-asyncio                       # not listed in requirements.txt
MONGODB_URI="mongodb://127.0.0.1:1/test" \
MONGODB_DATABASE=ally_pytest_unused \
python -m pytest tests -q -p no:cacheprovider
```

- **Always override `MONGODB_URI`** with a dead address as above. The unit tests
  mock the database, so this changes nothing for them — but it guarantees a
  stray test can never touch the shared Atlas dev database.
- A fresh checkout without `backend/.env` also needs a dummy
  `JWT_SECRET_KEY=<any long random string>` or settings validation fails at
  import time.
- Expected baseline: **2 failed, ~206 passed, 5 errors**. The failures are
  mocking problems in tests, not product bugs:
  `tests/support/test_help_support.py::test_faq_and_knowledge_base_workflow`
  (`MagicMock` awaited) and
  `tests/verification/test_worker_verification.py::test_reject_verification_workflow`
  (Beanie not initialised). The 5 errors are live-server scripts in
  `tests/address/test_addresses.py` (run them directly with
  `python tests/address/test_addresses.py` against a running backend; they need
  a DB).
- Tests that pass `User` mocks can hide bugs where production passes
  `CurrentUser` (string ids). Prefer realistic objects.
- Notification tests: `tests/notifications/test_worker_events.py`.
  Auth rate-limit tests: `tests/auth/test_forgot_password_rate_limit.py`.

## 9.2 Flutter tests

```bash
cd oops && flutter test
flutter analyze lib test
```

## 9.3 Live end-to-end test against a running backend

Needs: backend running, a customer account with at least one address (lat/long)
and **two** verified, available workers whose skill matches the category and
whose location is near the customer's address. Ask the owner for test
accounts; do not store their credentials in the repo.

Sequence (all JSON over `/api/v1`):

1. Login customer and workers → tokens.
2. Customer `POST /customer/bookings` (`custom_service`, `category_slug` = a
   worker skill, **unique date/time per run** to avoid `SCHEDULING_CONFLICT`).
3. Worker `GET /worker/marketplace` contains the booking.
4. Worker `POST /worker/applications`, then `POST /quotations`.
5. Customer `POST /customer/quotations/{id}/accept`.
6. Worker `PUT .../start-travel`, `arrive`, `start-work`, `complete`
   (paths under `/customer/worker/bookings/{id}/`).
7. Customer `PUT /customer/customer/bookings/{id}/confirm`, then
   `POST /customer/reviews`.
8. Check each recipient's `GET /notifications` ([06-notifications.md](06-notifications.md)).
9. Negative checks: other customer/worker on the same booking → 403; non-admin
   on `/admin/*` → 403; no token → 401; duplicate review/cancel → 400.

## 9.4 Testing OTP / email without a real mailbox (SMTP sink)

Goal: exercise signup and forgot-password end to end with no Gmail.

1. Email now goes through the Brevo HTTPS API (no SMTP), so there is no
   local SMTP sink. Run a tiny local HTTP stub that accepts
   `POST /v3/smtp/email`, saves the JSON body (it contains `htmlContent` /
   `textContent` with the OTP) and returns `201`.
2. Point `BREVO_TRANSACTIONAL_EMAIL_URL` (`app/email/provider.py`) at the stub
   in a throw-away local patch, or monkeypatch `httpx.AsyncClient.post` in a
   test. Set dummy `BREVO_API_KEY` / `SENDER_EMAIL` env values.
3. Start a **second** backend instance on another port with env overrides:
   ```bash
   BREVO_API_KEY=dummy SENDER_EMAIL=test@example.com \
   uvicorn app.main:app --host 127.0.0.1 --port 8001
   ```
4. Drive the API against `:8001` and read the OTP from the captured request
   (subject looks like `Your Ally Registration Code: 123456`).
   The automated version of this lives in
   `backend/tests/auth/test_brevo_email_verification.py`.

What to assert: unverified login blocked; wrong OTP → 400; right OTP verifies;
OTP reuse fails; forgot-password for an unknown email sends nothing and returns
the identical message; 5 wrong OTPs lock it; 5 rapid forgot-password requests
send **one** email.

## 9.5 Test-data etiquette (shared database)

- Title every test booking `[E2E TEST] ...`; use `@example.com` addresses for
  throw-away users.
- Do not delete or edit real users' data. Clean up only what you created, and
  say what you left behind in your PR/summary.
- Never call `/notifications/broadcast`, `/payments/refund` or admin mutations
  as part of tests.
- Notifications fan out to real test workers' in-app lists whenever a booking is
  created.

## 9.6 Debugging tips

- Backend logs include a request id; error bodies carry the same `request_id`.
- To run a second backend for experiments use another port (`--port 8001`).
- Hot reload a background `flutter run`: `kill -USR1 <flutter_tools pid>`.
- Android emulator screenshots from a script: `adb exec-out screencap -p > x.png`;
  taps: `adb shell input tap X Y`; text: `adb shell input text '...'`.

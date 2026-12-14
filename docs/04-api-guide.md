# 4. API guide

Base URL: `http://<host>:8000/api/v1`. About 214 routes; the authoritative
list is always `GET /openapi.json` (or `/docs` outside production). This page
gives you the conventions and a map.

## Conventions

- JSON in, JSON out. IDs are strings (ObjectId hex).
- **Auth:** `Authorization: Bearer <access_token>`. Get tokens from
  `POST /auth/login` (`data.tokens.access_token` / `refresh_token`). Refresh with
  `POST /auth/refresh`.
- **Success envelope** (auth routes): `{"success": true, "message": "...", "data": {...}}`.
  Many feature routes return the resource/list directly. Check the schema.
- **Error envelope:**
  ```json
  {"success": false, "error_code": "BOOKING_NOT_OWNED",
   "message": "You are not authorized ...", "details": [], "request_id": "ef12..."}
  ```
  Branch on `error_code`, not the message. Validation errors are `422`
  `VALIDATION_ERROR` with per-field `details`.
- Status codes you will see: 401 no/invalid token, 403 wrong role or not the
  owner, 404 missing, 400 business-rule violation (bad transition, duplicate,
  OTP wrong), 409 conflicts (`SCHEDULING_CONFLICT`, `DUPLICATE_APPLICATION`),
  422 validation.
- Pagination is route specific (`page`/`page_size` or `skip`/`limit`).
- Request id: every response has `request_id`; it is also in backend logs.

## Route map (prefix `/api/v1`)

| Area | Routes |
|------|--------|
| Auth | `/auth/register`, `verify-email`, `resend-email-otp`, `login`, `refresh`, `logout`, `logout-all`, `me`, `sessions`, `change-password`, `forgot-password`, `verify-password-reset-otp`, `reset-password`, `verify-phone`, `delete-account` |
| Catalogue | `/home`, `/categories`, `/services`, `/services/search`, `/search/trending` |
| Customer | `/customer/addresses`, `/customer/bookings` (+`/slots`, `/{id}`, `/{id}/status`, `/{id}/timeline`, `/{id}/messages`, `/{id}/cancel`, `/{id}/applicants`, `/{id}/quotations`, `/{id}/assigned-worker`, `/{id}/inspection/*`), `/customer/quotations/{id}/accept|reject`, `/customer/reviews` |
| Worker | `/worker/profile`, `/worker/dashboard`, `/worker/marketplace`, `/worker/applications`, `/worker/reviews`, `/worker/valid-skills`, `/quotations` (+`/worker`) |
| Worker job execution | `/customer/worker/bookings` and `.../{id}/start-travel|arrive|start-work|complete|status` (**prefix is `/customer/worker/`**) |
| Customer confirmation | `/customer/customer/bookings/{id}/confirm|completion` (**doubled prefix**) |
| Notifications | `/notifications`, `/unread-count`, `/read/{id}`, `/read-all`, `/preferences`, `/register-device` |
| Payments | `/payments/create-order|verify|webhook|refund`, `/payments/{id}` |
| Live | `/tracking/location`, `/tracking/{booking_id}`, `/sockets/status`; Socket.IO at `/socket.io` |
| Support/engagement | `/help/*`, `/support/*`, `/rewards`, `/referrals`, `/engagement/*` |
| Trust & safety | `/trust/*`, `/verification/*`, `/fraud/*`, `/reports`, `/moderation/*`, `/disputes`, `/privacy/*`, `/security/*` |
| Admin | `/admin/dashboard|customers|workers|jobs|payments|quotations|inspections|services|categories|verifications|reviews|audit-logs|settings|notifications|support/*` |

## Things that look like bugs but are intentional

- `/customer/worker/...` and `/customer/customer/...` prefixes (router mounting).
  Both mobile apps use them.
- `accepted` vs `assigned` are the same stage.
- `forgot-password` always returns 200 with the same message even for unknown
  emails or when rate limited (anti-enumeration).

## Dangerous endpoints (do not call casually)

- `POST /notifications/send` and `/notifications/broadcast`,
  `/admin/notifications/broadcast` message real users.
- `/payments/refund`, `DELETE /auth/delete-account`.
- Anything `/admin/...` that PATCHes or PUTs.

## Quick curl smoke test

```bash
BASE=http://localhost:8000/api/v1
TOKEN=$(curl -s $BASE/auth/login -H 'content-type: application/json' \
  -d '{"email":"<test-customer-email>","password":"<password>"}' \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["data"]["tokens"]["access_token"])')
curl -s $BASE/customer/bookings -H "Authorization: Bearer $TOKEN"
```

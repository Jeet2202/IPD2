# 8. Admin panel (`admin/`)

React + Vite single-page app for platform operators.

```bash
cd admin && npm install && npm run dev      # http://localhost:5173
npm run build                               # output in admin/dist
```

API base URL: `VITE_API_URL` (default `http://localhost:8000/api/v1`).
AI assistant widget URL: `VITE_AI_SERVICE_URL` (default `http://localhost:8000`,
change it if the AI service runs elsewhere).

## Pages (`admin/src/pages/`)

`dashboard`, `customers`, `workers`, `jobs`, `quotations`, `inspections`,
`payments`, `services`, `pricing`, `verification`, `reviews`, `complaints`
(support tickets), `notifications`, `audit_logs`, `analytics`, `reports`,
`settings`, `admins`, `ai`, `auth` (login).

Services in `admin/src/services/` (`adminService.js`, `supportService.js`,
`reviewService.js`) call the backend with
`Authorization: Bearer <admin_auth_token>` from `localStorage`.

## Authentication (important)

1. `pages/auth/AdminLogin.jsx` posts `{email, password, role: "admin"}` to
   `/auth/login`.
2. On success it stores `admin_auth_token` (and refresh token / user id / name)
   in `localStorage`, then navigates to `/admin/dashboard`.
3. `components/common/ProtectedRoute.jsx` redirects to `/admin/login` when
   `admin_auth_token` is missing — **in every environment**, including Vite dev.
4. The backend independently enforces role `admin` on every `/admin/*` route
   (401 without a valid token, 403 for customers/workers).

So you need a real admin user. Older notes about a "demo token" or an open dev
mode are obsolete. Keep admin credentials out of the repo; ask the owner.

## Backend endpoints used

`GET /admin/dashboard`, `/admin/customers`, `/admin/workers(+/{id})`,
`/admin/jobs`, `/admin/quotations`, `/admin/inspections`, `/admin/payments`,
`/admin/services`, `/admin/categories`, `/admin/verifications(+review)`,
`/admin/reviews`, `/admin/audit-logs`, `/admin/settings`,
`/admin/notifications(+broadcast)`, `/admin/support/*`.

Read-only GETs are safe to explore. Mutations (PATCH/PUT/POST, notification
broadcast) affect the shared dev database and real notification lists.

## Gotchas

- Admin router code lives in `backend/app/admin/router.py`. Two
  `WorkerVerification` models exist (core vs admin) and are imported under
  aliases — see [01-architecture.md](01-architecture.md).
- Beanie query expressions cannot be combined with Python `|`; use
  `beanie.operators.In/Or` (this crashed the dashboard once).
- Open PR #2 ("Admin: save service and category changes to the backend") covers
  catalogue editing from the panel.

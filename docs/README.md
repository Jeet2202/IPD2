# Ally (KaamSetu) — Agent & Developer Guide

Ally is a home-services marketplace for India. **Customers** book trades
(electrician, plumber, painter, cleaner ...), **workers / partners** take the
jobs, and an **admin** team runs the platform.

This `docs/` folder explains how the whole system works so a new developer or
AI agent can be productive without reading every file. Read in this order:

| # | File | What it answers |
|---|------|-----------------|
| 1 | [01-architecture.md](01-architecture.md) | What are the parts, how do they talk, which tech |
| 2 | [02-local-setup.md](02-local-setup.md) | How to run backend, app, admin panel; env vars; gotchas |
| 3 | [03-booking-lifecycle.md](03-booking-lifecycle.md) | The core business flow: customer ↔ worker, statuses, rules |
| 4 | [04-api-guide.md](04-api-guide.md) | API conventions, auth, route map, odd URL prefixes |
| 5 | [05-auth-otp-email.md](05-auth-otp-email.md) | Signup, login, OTP, forgot password, SMTP, admin auth |
| 6 | [06-notifications.md](06-notifications.md) | Which events notify whom, how to add a trigger |
| 7 | [07-flutter-app.md](07-flutter-app.md) | Mobile app layout, env config, demo-data switch, APK builds |
| 8 | [08-admin-panel.md](08-admin-panel.md) | React admin panel |
| 9 | [09-testing.md](09-testing.md) | Unit tests, live end-to-end recipe, SMTP sink, test data rules |
| 10 | [10-known-issues.md](10-known-issues.md) | Open bugs and gaps — read before "fixing" something |
| 11 | [11-agent-playbook.md](11-agent-playbook.md) | Team rules: branches, PRs, what never to touch |

Related existing docs: `documentation.md` (Razorpay payment flow),
`backend/README.md`, `backend/PHASE7_ARCHITECTURE.md`, `ai-service/README.md`.

## 60-second overview

```
 Flutter app (oops/)  ──HTTP /api/v1──►  FastAPI backend (backend/)  ──►  MongoDB Atlas
  customer + worker UIs   + Socket.IO      Beanie ODM, JWT auth
                                              ▲
 React admin (admin/)  ──HTTP /api/v1─────────┘        AI service (ai-service/, FastAPI)
```

The happy path of one job:

1. Customer creates a **booking** (`pending`).
2. Eligible nearby workers are notified, see it in the **marketplace**, and
   **apply**; a worker may send a **quotation**.
3. Customer **accepts a quotation** (or picks an applicant) → worker assigned.
4. Worker: on the way → arrived → in progress → **work completed**.
5. Customer **confirms** completion, then **reviews** the worker.

Details, status names and rules: [03-booking-lifecycle.md](03-booking-lifecycle.md).

## Repo map

| Path | What it is |
|------|------------|
| `backend/` | FastAPI + Beanie (MongoDB). All business logic and the REST/Socket.IO API. Python **3.11 only**. |
| `oops/` | Flutter app (package name `oops`, user-facing name **Ally**). Customer and worker flows in one app. |
| `admin/` | React + Vite admin web panel. |
| `ai-service/` | Separate FastAPI microservice for the AI assistant (Python 3.12+). |
| `docs/` | This documentation. |
| `documentation.md` | Razorpay payment integration guide. |
| `*_PLAN*.md`, `APP_IMPROVEMENT_PLAN.md` | UI/UX planning notes. |

## Three things that surprise people

1. **The dev database is shared MongoDB Atlas.** `backend/.env` points at it.
   Anything you create is visible to the whole team. Mark test data
   `[E2E TEST]` and never run destructive scripts. See
   [09-testing.md](09-testing.md).
2. **The Flutter app shows demo data by default** (`DEMO_DATA=true`): service
   ratings like ★4.5, wallet/earnings numbers are *samples*. See
   [07-flutter-app.md](07-flutter-app.md).
3. **OTP emails do not work until SMTP is configured.** Without
   `SMTP_USERNAME`/`SMTP_PASSWORD` in `backend/.env`, signup and forgot-password
   generate an OTP but cannot deliver it. See
   [05-auth-otp-email.md](05-auth-otp-email.md).

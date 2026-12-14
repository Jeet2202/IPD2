# 3. Booking lifecycle (the core business flow)

Source of truth in code: `backend/app/booking/config.py`
(`BookingLifecycleConfig`), `backend/app/utils/enums.py` (`BookingStatus`,
`BookingType`, `ApplicationStatus`, `QuotationStatus`).

## Booking types (`BookingType`)

| Value | Meaning |
|-------|---------|
| `normal_service` / `predefined_service` | Customer picks a catalogue service with a price range. |
| `custom_service` | Customer describes a job (`custom_title`, `custom_description`, `custom_budget`, `category_slug`). |
| `inspection_request` | Flat-fee diagnostic visit first (see `documentation.md` for the ₹99 payment flow). |

## Statuses (`BookingStatus`)

```
pending ──► assigned / accepted ──► worker_en_route ──► arrived ──► in_progress
                                                                          │
                                         customer_confirmed ◄── work_completed ──► completed (legacy)
cancelled  (from pending, assigned, accepted, worker_en_route, arrived)
```

- `assigned` and `accepted` are aliases (legacy). A quotation/applicant accept
  produces `accepted` or `assigned`.
- Terminal (immutable) statuses: `customer_confirmed`, `completed`, `cancelled`.
- Illegal moves are rejected with `INVALID_STATUS_TRANSITION` /
  `BOOKING_TERMINATED`.
- Every change appends a `BookingTimelineEvent` to `booking.timeline`
  (`GET /customer/bookings/{id}/timeline`).

## Step by step

### 1. Customer creates a booking
`POST /api/v1/customer/bookings` — needs `address_id` (customer must have an
address with coordinates), `booking_type`, schedule (`scheduled_date`,
`scheduled_time`) and either `service_id` or the custom fields.
Validation: no past dates; `422` for missing address.
Side effect: **eligible workers are notified** ([06-notifications.md](06-notifications.md)).

### 2. Worker finds the job
`GET /worker/marketplace` (feed) / `GET /worker/marketplace/{id}`. A worker sees
a booking only if it matches their profile: verified, profile completed,
available, has a location, skill matches the booking's `category_slug`, and the
job is inside their `working_radius_km`.

### 3. Worker applies and (optionally) quotes
- `POST /worker/applications` `{booking_id, cover_letter?, proposed_price?}`.
  - One application per worker per booking (`DUPLICATE_APPLICATION`).
  - **Scheduling conflict:** a worker cannot hold two *active* applications for
    the same date/time slot (`SCHEDULING_CONFLICT`). Note: cancelling a booking
    currently leaves applications `pending`, so they still block the slot
    ([10-known-issues.md](10-known-issues.md)).
- `POST /quotations` `{booking_id, application_id, labour_cost, material_cost,
  inspection_charge, additional_charges, tax_amount, discount_amount,
  estimated_duration, validity_date, is_draft ...}`. Submitted quotes
  notify the customer.

### 4. Customer assigns a worker — two paths
| Path | Endpoints | Result |
|------|-----------|--------|
| **Quotation** | `GET /customer/bookings/{id}/quotations`, `POST /customer/quotations/{qid}/accept` or `/reject` | Accept assigns the worker, sets final price, rejects the other submitted quotes and the other applications. |
| **Applicant** | `GET /customer/bookings/{id}/applicants`, `POST /customer/bookings/{id}/applicants/{application_id}/accept` | Assigns that worker; others rejected. |

`GET /customer/bookings/{id}/assigned-worker` returns the worker card.

### 5. Worker executes the job
Worker status endpoints live under a **`/customer/worker/...`** prefix (a quirk
of how the router is mounted — do not "fix" the URL, the apps depend on it):

```
PUT /customer/worker/bookings/{id}/start-travel   → worker_en_route
PUT /customer/worker/bookings/{id}/arrive         → arrived
PUT /customer/worker/bookings/{id}/start-work     → in_progress
PUT /customer/worker/bookings/{id}/complete       → work_completed
      body: {completion_notes, work_summary, before_photos[], after_photos[]}
```

Only the **assigned** worker may call these (others get 403).

### 6. Customer confirms and reviews
```
PUT  /customer/customer/bookings/{id}/confirm     → customer_confirmed   (note the doubled prefix)
POST /customer/reviews   → 5 ratings required
```
Review body: `booking_id`, `overall_rating`, `punctuality_rating`,
`quality_rating`, `professionalism_rating`, `communication_rating`
(+ optional title/comment/`would_recommend`). One review per booking
(duplicate → 400). It updates the worker's rating metrics.
`AUTO_CONFIRMATION_DELAY_HOURS = 24` exists in config for auto-confirmation but
check whether a job actually runs it before relying on it.

## Cancellation rules

`POST /customer/bookings/{id}/cancel` `{reason?}`

- Allowed statuses: `pending`, `assigned`, `accepted`, `worker_en_route`, `arrived`.
- **A customer cannot cancel once a quotation was accepted or a worker is
  assigned** (`QUOTATION_ALREADY_ACCEPTED`). The assigned worker or an admin can.
- Cancelling twice → `BOOKING_TERMINATED`.
- Notifies the assigned worker and workers with pending applications.

## Ownership & permission matrix

| Action | Customer (owner) | Other customer | Assigned worker | Other worker | Admin |
|--------|:---:|:---:|:---:|:---:|:---:|
| View/cancel booking | ✔ | 403 | cancel ✔ | 403 | ✔ |
| Applicants list/accept | ✔ | 403 | — | — | ✔ |
| Status updates (travel…complete) | — | — | ✔ | 403 | — |
| Confirm completion, review | ✔ | 403 | — | — | — |

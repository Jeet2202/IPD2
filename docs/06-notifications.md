# 6. Notifications

Two layers:

1. **In-app list** — every notification is saved to the `notifications`
   collection and shown via `GET /notifications` (+ `unread-count`,
   `PUT /read/{id}`, `read-all`). Works with no extra setup.
2. **Push (FCM)** — sent only if `FIREBASE_CREDENTIALS_PATH` is set and the user
   registered a device token (`POST /notifications/register-device`). **Not
   configured in dev**, so in dev only the in-app list works.

Per-user preferences (`/notifications/preferences`): booking notifications,
AI notifications, quiet hours. All booking/quotation/job types below follow the
**booking notifications** switch. Admin broadcasts and system announcements
cannot be disabled.

## Code map

| File | Role |
|------|------|
| `app/notifications/templates.py` | `NotificationType` enum and `get_notification_template()` (title/body). |
| `app/notifications/service.py` | `NotificationService._process_single_notification(user_id, type, data)`: preferences → template → save → FCM. `find_eligible_workers_for_booking()`. |
| `app/notifications/worker_events.py` | Non-raising helpers `notify_*` + `spawn()` used by the booking/quotation/review code. |
| `app/quotation/service.py` | Sends `QUOTATION_RECEIVED` to the customer (the original trigger). |

## Who gets what (current behaviour)

| Event | Recipient | Type (title) | Triggered from |
|-------|-----------|--------------|----------------|
| Booking created | each **eligible** worker | `BOOKING_CREATED` ("New Booking Request") | `booking/service.py::create_booking` |
| Worker submits a quotation | customer | `QUOTATION_RECEIVED` ("New Quotation") | `quotation/service.py` |
| Customer accepts a quotation | that worker | `QUOTATION_ACCEPTED` | `quotation/service.py::accept_quotation` |
| …same accept | other workers whose *submitted* quotes were auto-rejected | `QUOTATION_REJECTED` | same |
| Customer rejects a quotation | that worker | `QUOTATION_REJECTED` | `reject_quotation` |
| Customer accepts an applicant | that worker | `JOB_ASSIGNED` ("You got the job") | `booking/router.py::accept_booking_applicant` |
| Booking cancelled by customer/admin | assigned worker + workers with *pending* applications | `JOB_CANCELLED` | `booking/service.py::cancel_booking` |
| Customer confirms completion | assigned worker | `JOB_CONFIRMED` ("Work confirmed") | `confirm_booking_completion` |
| Customer reviews the worker | that worker | `REVIEW_RECEIVED` ("New review") | `review/service.py::create_review` |

**Eligible worker** (`find_eligible_workers_for_booking`): active user,
`is_verified`, `profile_completed`, `availability == available`, has
`current_location`, skills contain the booking's `category_slug`, and within
`working_radius_km` (haversine) of the booking location.

## Not implemented yet (types exist, nothing fires them)

Customer-facing: `BOOKING_ACCEPTED`, `BOOKING_ASSIGNED`, `BOOKING_COMPLETED`,
`WORKER_ARRIVING`, `WORKER_REACHED`, `BOOKING_CANCELLED` (when a worker cancels).
Customers currently learn about status changes only by refreshing/polling and
via Socket.IO events. Implementing these is a natural next task.

## How to add a notification trigger

1. Add a value to `NotificationType` and a branch in `get_notification_template`
   (use `data` for placeholders).
2. If it should respect the booking preference, add it to the list in
   `NotificationService._is_allowed_by_preferences`.
3. Add an `async def notify_xxx(...)` in `worker_events.py` that resolves the
   recipient(s) and calls `_send(user_id, type, data)`. Keep it non-raising.
4. Call it at the end of the successful operation with
   `spawn(notify_xxx(...))` (fire-and-forget; never `await` it inside the
   request path, never let it fail the request).
5. Add a unit test next to `tests/notifications/test_worker_events.py` (patch
   `app.notifications.service.notification_service`).

## Testing notes

- A notification is created even with no device token; check
  `GET /notifications` as the recipient.
- Test accounts that share a time slot will hit `SCHEDULING_CONFLICT` when they
  apply — use different `scheduled_time`/`scheduled_date` per test booking.
- Creating a booking notifies every eligible worker (in-app only in dev).

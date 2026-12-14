"""
Worker-facing notification triggers.

Each ``notify_*`` coroutine resolves who should hear about a marketplace event
and hands the message to ``NotificationService``. They never raise: a failed
notification must not fail the booking/quotation/review request that caused it.

Call sites fire them with :func:`spawn` so the API response is not delayed by
the notification fan-out.
"""

from __future__ import annotations

import asyncio
import logging
from typing import Any, Coroutine

from app.notifications.templates import NotificationType

logger = logging.getLogger(__name__)

# Strong references so fire-and-forget tasks are not garbage collected mid-flight.
_background_tasks: set[asyncio.Task] = set()


def spawn(coro: Coroutine[Any, Any, Any]) -> None:
    """Run ``coro`` in the background; silently drop it if there is no running loop."""
    try:
        loop = asyncio.get_running_loop()
    except RuntimeError:
        coro.close()
        return
    task = loop.create_task(coro)
    _background_tasks.add(task)
    task.add_done_callback(_background_tasks.discard)


def _booking_context(booking: Any) -> dict[str, Any]:
    snapshot = getattr(booking, "service_snapshot", None)
    return {
        "booking_id": str(booking.id),
        "booking_number": getattr(booking, "booking_number", None),
        "service_name": getattr(snapshot, "name", None) or "a service",
    }


async def _send(user_id: Any, notif_type: str, data: dict[str, Any]) -> None:
    from app.notifications.service import notification_service

    try:
        await notification_service._process_single_notification(
            user_id=str(user_id), notif_type=notif_type, data=data
        )
    except Exception:  # pragma: no cover - defensive, service already catches
        logger.exception("Worker notification '%s' failed for user %s", notif_type, user_id)


async def notify_new_job(booking: Any) -> None:
    """A customer posted a booking: tell every eligible worker nearby."""
    try:
        from app.notifications.service import notification_service

        worker_ids = await notification_service.find_eligible_workers_for_booking(booking)
    except Exception:
        logger.exception("Could not resolve eligible workers for booking %s", booking.id)
        return
    data = _booking_context(booking)
    for worker_id in worker_ids:
        await _send(worker_id, NotificationType.BOOKING_CREATED, data)


async def notify_job_assigned(booking: Any, worker_id: Any) -> None:
    """The customer picked this worker (applicant accepted)."""
    if worker_id is None:
        return
    await _send(worker_id, NotificationType.JOB_ASSIGNED, _booking_context(booking))


async def notify_quotation_decision(
    booking: Any, worker_id: Any, quotation_id: Any, accepted: bool
) -> None:
    """The customer accepted (or rejected) a worker's quotation."""
    if worker_id is None:
        return
    data = {**_booking_context(booking), "quotation_id": str(quotation_id)}
    notif_type = (
        NotificationType.QUOTATION_ACCEPTED if accepted else NotificationType.QUOTATION_REJECTED
    )
    await _send(worker_id, notif_type, data)


async def notify_job_cancelled(booking: Any, cancelled_by_user_id: Any = None) -> None:
    """A booking was cancelled: tell the assigned worker and pending applicants."""
    from app.application.models import JobApplication
    from app.utils.enums import ApplicationStatus

    recipients: set[str] = set()
    if getattr(booking, "worker_id", None) is not None:
        recipients.add(str(booking.worker_id))
    try:
        pending = await JobApplication.find(
            JobApplication.booking_id == booking.id,
            JobApplication.application_status == ApplicationStatus.PENDING,
        ).to_list()
        recipients.update(str(a.worker_id) for a in pending)
    except Exception:
        logger.exception("Could not load applicants for cancelled booking %s", booking.id)
    if cancelled_by_user_id is not None:
        recipients.discard(str(cancelled_by_user_id))

    data = _booking_context(booking)
    for worker_id in recipients:
        await _send(worker_id, NotificationType.JOB_CANCELLED, data)


async def notify_job_confirmed(booking: Any) -> None:
    """The customer confirmed the work is complete."""
    if getattr(booking, "worker_id", None) is None:
        return
    await _send(booking.worker_id, NotificationType.JOB_CONFIRMED, _booking_context(booking))


async def notify_review_received(review: Any, booking: Any | None = None) -> None:
    """A customer reviewed the worker."""
    data = {
        "booking_id": str(review.booking_id),
        "review_id": str(review.id),
        "rating": f"{float(review.overall_rating):.1f}",
    }
    if booking is not None:
        data.update(_booking_context(booking))
    await _send(review.worker_id, NotificationType.REVIEW_RECEIVED, data)

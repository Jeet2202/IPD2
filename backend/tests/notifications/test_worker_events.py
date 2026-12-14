"""Worker-facing notification triggers (app.notifications.worker_events)."""

from types import SimpleNamespace
from unittest.mock import AsyncMock, MagicMock, patch

import pytest

from app.notifications import worker_events
from app.notifications.service import NotificationService
from app.notifications.templates import NotificationType, get_notification_template


def _booking(worker_id=None):
    return SimpleNamespace(
        id="b1",
        booking_number="KS1",
        worker_id=worker_id,
        service_snapshot=SimpleNamespace(name="Fan Repair"),
    )


@pytest.fixture
def sent():
    """Capture every (user_id, type, data) handed to the notification service."""
    svc = MagicMock()
    svc._process_single_notification = AsyncMock()
    svc.find_eligible_workers_for_booking = AsyncMock(return_value=["w1", "w2"])
    with patch("app.notifications.service.notification_service", svc):
        yield svc


def _calls(svc):
    return [
        (c.kwargs["user_id"], c.kwargs["notif_type"], c.kwargs["data"])
        for c in svc._process_single_notification.await_args_list
    ]


@pytest.mark.parametrize(
    "ntype,title",
    [
        (NotificationType.JOB_ASSIGNED, "You got the job"),
        (NotificationType.JOB_CANCELLED, "Job cancelled"),
        (NotificationType.JOB_CONFIRMED, "Work confirmed"),
        (NotificationType.REVIEW_RECEIVED, "New review"),
    ],
)
def test_templates_for_new_types(ntype, title):
    got_title, body = get_notification_template(
        ntype, {"service_name": "Fan Repair", "booking_number": "KS1", "rating": "4.5"}
    )
    assert got_title == title
    assert body


def test_job_label_falls_back_without_booking_number():
    _, body = get_notification_template(NotificationType.JOB_ASSIGNED, {})
    assert body.startswith("The job")


@pytest.mark.parametrize(
    "ntype",
    [
        NotificationType.JOB_ASSIGNED,
        NotificationType.JOB_CANCELLED,
        NotificationType.JOB_CONFIRMED,
        NotificationType.REVIEW_RECEIVED,
    ],
)
def test_new_types_follow_booking_notification_preference(ntype):
    svc = NotificationService()
    off = SimpleNamespace(
        quiet_hours_enabled=False, booking_notifications=False, ai_notifications=True
    )
    on = SimpleNamespace(
        quiet_hours_enabled=False, booking_notifications=True, ai_notifications=True
    )
    assert svc._is_allowed_by_preferences(ntype, off) is False
    assert svc._is_allowed_by_preferences(ntype, on) is True


async def test_new_job_goes_to_every_eligible_worker(sent):
    await worker_events.notify_new_job(_booking())
    calls = _calls(sent)
    assert [c[0] for c in calls] == ["w1", "w2"]
    assert all(c[1] == NotificationType.BOOKING_CREATED for c in calls)
    assert calls[0][2]["service_name"] == "Fan Repair"


async def test_new_job_survives_lookup_failure(sent):
    sent.find_eligible_workers_for_booking.side_effect = RuntimeError("db down")
    await worker_events.notify_new_job(_booking())
    sent._process_single_notification.assert_not_awaited()


async def test_quotation_accepted_and_rejected_types(sent):
    await worker_events.notify_quotation_decision(_booking(), "w1", "q1", accepted=True)
    await worker_events.notify_quotation_decision(_booking(), "w2", "q2", accepted=False)
    calls = _calls(sent)
    assert calls[0][:2] == ("w1", NotificationType.QUOTATION_ACCEPTED)
    assert calls[1][:2] == ("w2", NotificationType.QUOTATION_REJECTED)
    assert calls[0][2]["quotation_id"] == "q1"


async def test_job_assigned_ignores_missing_worker(sent):
    await worker_events.notify_job_assigned(_booking(), None)
    sent._process_single_notification.assert_not_awaited()
    await worker_events.notify_job_assigned(_booking(), "w1")
    assert _calls(sent)[0][:2] == ("w1", NotificationType.JOB_ASSIGNED)


async def test_job_confirmed_needs_assigned_worker(sent):
    await worker_events.notify_job_confirmed(_booking(worker_id=None))
    sent._process_single_notification.assert_not_awaited()
    await worker_events.notify_job_confirmed(_booking(worker_id="w1"))
    assert _calls(sent)[0][:2] == ("w1", NotificationType.JOB_CONFIRMED)


async def test_cancel_notifies_assigned_worker_and_pending_applicants_once(sent):
    applicants = [SimpleNamespace(worker_id="w2"), SimpleNamespace(worker_id="w3")]
    fake_app = MagicMock()
    fake_app.find.return_value.to_list = AsyncMock(return_value=applicants)
    with patch("app.application.models.JobApplication", fake_app):
        await worker_events.notify_job_cancelled(
            _booking(worker_id="w2"), cancelled_by_user_id="customer-1"
        )
    calls = _calls(sent)
    assert sorted(c[0] for c in calls) == ["w2", "w3"]  # w2 only once
    assert all(c[1] == NotificationType.JOB_CANCELLED for c in calls)


async def test_cancel_does_not_notify_the_canceller(sent):
    fake_app = MagicMock()
    fake_app.find.return_value.to_list = AsyncMock(return_value=[])
    with patch("app.application.models.JobApplication", fake_app):
        await worker_events.notify_job_cancelled(
            _booking(worker_id="w1"), cancelled_by_user_id="w1"
        )
    sent._process_single_notification.assert_not_awaited()


async def test_review_received_includes_rating(sent):
    review = SimpleNamespace(
        id="r1", booking_id="b1", worker_id="w1", overall_rating=4.5
    )
    await worker_events.notify_review_received(review, _booking())
    user_id, ntype, data = _calls(sent)[0]
    assert (user_id, ntype) == ("w1", NotificationType.REVIEW_RECEIVED)
    assert data["rating"] == "4.5"
    assert data["service_name"] == "Fan Repair"


def test_spawn_without_running_loop_is_a_noop():
    async def never():  # pragma: no cover - must not run
        raise AssertionError("should not execute")

    worker_events.spawn(never())  # no loop: must neither raise nor warn

"""Forgot-password must respect the OTP resend cooldown / limits (no inbox flooding)."""

from types import SimpleNamespace
from unittest.mock import AsyncMock, MagicMock, patch

import pytest

from app.auth.schemas import ForgotPasswordRequest
from app.auth.service import AuthService
from app.core.exceptions import BadRequestException

PAYLOAD = ForgotPasswordRequest(email="user@example.com")
USER = SimpleNamespace(id="u1", is_active=True, full_name="U Ser")


@pytest.fixture
def mocks():
    with patch("app.auth.service.AuthRepository.find_user_by_email", new=AsyncMock(return_value=USER)) as find, \
         patch("app.auth.service.OTPService.resend_otp", new=AsyncMock(return_value=("123456", MagicMock()))) as resend, \
         patch("app.auth.service.AuthService._queue_otp_email", new=MagicMock()) as queue:
        yield SimpleNamespace(find=find, resend=resend, queue=queue)


async def test_first_request_sends_one_email(mocks):
    await AuthService.forgot_password(PAYLOAD)
    mocks.resend.assert_awaited_once()
    assert mocks.resend.await_args.kwargs["purpose"] == "password_reset"
    mocks.queue.assert_called_once()
    assert mocks.queue.call_args.kwargs["otp_code"] == "123456"


@pytest.mark.parametrize("code", ["OTP_RESEND_COOLDOWN", "OTP_MAX_RESEND_EXCEEDED"])
async def test_rate_limited_request_skips_email_but_returns_normally(mocks, code):
    mocks.resend.side_effect = BadRequestException(message="slow down", error_code=code)
    result = await AuthService.forgot_password(PAYLOAD)  # must not raise
    assert result is None
    mocks.queue.assert_not_called()


async def test_other_bad_requests_are_not_swallowed(mocks):
    mocks.resend.side_effect = BadRequestException(message="bad", error_code="IDENTIFIER_REQUIRED")
    with pytest.raises(BadRequestException):
        await AuthService.forgot_password(PAYLOAD)


async def test_unknown_email_sends_nothing(mocks):
    mocks.find.return_value = None
    await AuthService.forgot_password(PAYLOAD)
    mocks.resend.assert_not_awaited()
    mocks.queue.assert_not_called()


async def test_inactive_account_sends_nothing(mocks):
    mocks.find.return_value = SimpleNamespace(id="u2", is_active=False, full_name="X")
    await AuthService.forgot_password(PAYLOAD)
    mocks.resend.assert_not_awaited()
    mocks.queue.assert_not_called()

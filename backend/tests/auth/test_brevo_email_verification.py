"""Unit tests for Brevo Transactional Email REST API integration and Customer/Worker OTP flows."""

from datetime import datetime, timezone
from types import SimpleNamespace
from unittest.mock import AsyncMock, MagicMock, patch

import httpx
import pytest
from beanie import PydanticObjectId
from fastapi import BackgroundTasks
from pydantic import SecretStr

from app.main import app

from app.auth.schemas import RegisterRequest, ResendEmailOTPRequest, VerifyEmailRequest
from app.auth.service import AuthService
from app.core.config import Settings, settings
from app.core.exceptions import AppException
from app.email.exceptions import EmailProviderConfigException, EmailSendFailedException
from app.email.provider import (
    BREVO_TRANSACTIONAL_EMAIL_URL,
    BrevoEmailProvider,
    get_email_provider,
)
from app.email.service import EmailService
from app.utils.enums import UserRole


def _fake_response(status_code: int, json_body: dict | None = None) -> httpx.Response:
    request = httpx.Request("POST", BREVO_TRANSACTIONAL_EMAIL_URL)
    return httpx.Response(status_code=status_code, json=json_body or {}, request=request)


def _mock_async_client(post_side_effect=None, post_return_value=None):
    client = MagicMock()
    if post_side_effect is not None:
        client.post = AsyncMock(side_effect=post_side_effect)
    else:
        client.post = AsyncMock(return_value=post_return_value)

    cm = MagicMock()
    cm.__aenter__ = AsyncMock(return_value=client)
    cm.__aexit__ = AsyncMock(return_value=None)
    return cm, client


@pytest.fixture
def brevo_settings(monkeypatch):
    monkeypatch.setattr(settings, "BREVO_API_KEY", SecretStr("test-brevo-secret-key"))
    monkeypatch.setattr(settings, "SENDER_EMAIL", "verified@example.com")
    monkeypatch.setattr(settings, "SENDER_NAME", "MyApp")


async def test_brevo_provider_sends_expected_request(brevo_settings):
    cm, client = _mock_async_client(
        post_return_value=_fake_response(201, {"messageId": "<msg-123@brevo.com>"})
    )
    with patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        provider = get_email_provider()
        assert isinstance(provider, BrevoEmailProvider)
        ok = await provider.send_email(
            to_email="customer@example.com",
            subject="Your Ally Registration Code: 482910",
            html_content="<p>OTP: 482910</p>",
            text_content="OTP: 482910",
        )

    assert ok is True
    client.post.assert_awaited_once()
    call = client.post.await_args
    assert call.args[0] == BREVO_TRANSACTIONAL_EMAIL_URL
    assert call.kwargs["headers"] == {
        "api-key": "test-brevo-secret-key",
        "Content-Type": "application/json",
        "Accept": "application/json",
    }
    assert call.kwargs["json"] == {
        "sender": {"name": "MyApp", "email": "verified@example.com"},
        "to": [{"email": "customer@example.com"}],
        "subject": "Your Ally Registration Code: 482910",
        "htmlContent": "<p>OTP: 482910</p>",
        "textContent": "OTP: 482910",
    }


async def test_brevo_missing_credentials_raises_without_http(monkeypatch):
    monkeypatch.setattr(settings, "BREVO_API_KEY", SecretStr(""))
    monkeypatch.setattr(settings, "SENDER_EMAIL", "")
    provider = BrevoEmailProvider()

    with patch("app.email.provider.httpx.AsyncClient") as client_cls:
        with pytest.raises(EmailProviderConfigException):
            await provider.send_email("u@example.com", "Subj", "<p>Hi</p>")
        client_cls.assert_not_called()


async def test_brevo_invalid_recipient_rejected_locally(brevo_settings):
    provider = BrevoEmailProvider()
    with patch("app.email.provider.httpx.AsyncClient") as client_cls:
        with pytest.raises(EmailSendFailedException) as exc:
            await provider.send_email("not-an-email", "Subj", "<p>Hi</p>")
        assert exc.value.status_code == 400
        client_cls.assert_not_called()


@pytest.mark.parametrize(
    ("status_code", "body", "exc_cls", "expected_status"),
    [
        (401, {"code": "unauthorized", "message": "Key not found"}, EmailProviderConfigException, 500),
        (403, {"code": "permission_denied", "message": "Sender not authorized"}, EmailProviderConfigException, 500),
        (400, {"code": "invalid_parameter", "message": "Sender email is unverified"}, EmailProviderConfigException, 500),
        (400, {"code": "invalid_parameter", "message": "Invalid to email address"}, EmailSendFailedException, 400),
        (429, {"code": "too_many_requests", "message": "Rate limit exceeded"}, EmailSendFailedException, 429),
        (500, {"message": "Upstream internal error"}, EmailSendFailedException, 502),
    ],
)
async def test_brevo_api_error_handling_never_exposes_key(
    brevo_settings,
    status_code,
    body,
    exc_cls,
    expected_status,
):
    cm, _ = _mock_async_client(post_return_value=_fake_response(status_code, body))
    provider = BrevoEmailProvider()

    with patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        with pytest.raises(exc_cls) as exc:
            await provider.send_email("u@example.com", "Subj", "<p>Hi</p>")

    assert exc.value.status_code == expected_status
    assert "test-brevo-secret-key" not in str(exc.value.message)
    assert "test-brevo-secret-key" not in str(exc.value.details)


@pytest.mark.parametrize(
    ("transport_exc", "expected_status"),
    [
        (httpx.ReadTimeout("timed out"), 504),
        (httpx.ConnectError("connection refused"), 503),
    ],
)
async def test_brevo_network_and_timeout_errors(brevo_settings, transport_exc, expected_status):
    cm, _ = _mock_async_client(post_side_effect=transport_exc)
    provider = BrevoEmailProvider()

    with patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        with pytest.raises(EmailSendFailedException) as exc:
            await provider.send_email("u@example.com", "Subj", "<p>Hi</p>")

    assert exc.value.status_code == expected_status
    assert "test-brevo-secret-key" not in exc.value.message


@pytest.mark.parametrize("role", [UserRole.CUSTOMER, UserRole.WORKER])
async def test_customer_and_worker_registration_send_otp_via_brevo(brevo_settings, role):
    user_id = PydanticObjectId()
    fake_user = SimpleNamespace(
        id=user_id,
        email=f"{role.value}@example.com",
        phone="9876543210",
        full_name="Test User",
        role=role,
        is_active=True,
        is_email_verified=False,
        is_phone_verified=False,
        last_login=None,
        created_at=datetime.now(timezone.utc),
    )
    payload = RegisterRequest(
        email=fake_user.email,
        phone="9876543210",
        password="StrongPassword123!",
        first_name="Test",
        last_name="User",
        role=role,
    )
    bg = BackgroundTasks()

    cm, client = _mock_async_client(
        post_return_value=_fake_response(201, {"messageId": "<reg-1@brevo.com>"})
    )
    fresh_email_service = EmailService(provider=BrevoEmailProvider())

    with patch("app.auth.service.AuthRepository.email_exists", new=AsyncMock(return_value=False)), \
         patch("app.auth.service.AuthRepository.phone_exists", new=AsyncMock(return_value=False)), \
         patch("app.auth.service.AuthRepository.create_user", new=AsyncMock(return_value=fake_user)), \
         patch("app.auth.service.AuthService.create_customer_profile", new=AsyncMock()) as cust_prof, \
         patch("app.auth.service.AuthService.create_worker_profile", new=AsyncMock()) as work_prof, \
         patch("app.auth.service.OTPService.generate_otp", new=AsyncMock(return_value=("654321", MagicMock()))), \
         patch("app.auth.service.email_service", fresh_email_service), \
         patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        user_resp, info = await AuthService.register(payload, background_tasks=bg)
        assert len(bg.tasks) == 0

    assert user_resp.role == role
    assert info["registration_status"] == "pending_email_verification"
    assert info["email_delivery_status"] == "sent"

    if role == UserRole.CUSTOMER:
        cust_prof.assert_awaited_once_with(user_id)
        work_prof.assert_not_awaited()
    else:
        work_prof.assert_awaited_once_with(user_id)
        cust_prof.assert_not_awaited()

    sent_json = client.post.await_args.kwargs["json"]
    assert sent_json["sender"] == {"name": "MyApp", "email": "verified@example.com"}
    assert sent_json["to"] == [{"email": fake_user.email}]
    assert "654321" in sent_json["subject"]
    assert "654321" in sent_json["htmlContent"]
    assert "654321" in sent_json["textContent"]


async def test_failed_brevo_delivery_does_not_consume_otp(brevo_settings):
    cm, _ = _mock_async_client(
        post_return_value=_fake_response(401, {"code": "unauthorized", "message": "Invalid API key"})
    )
    fresh_email_service = EmailService(provider=BrevoEmailProvider())

    with patch("app.auth.service.email_service", fresh_email_service), \
         patch("app.otp.repository.OTPRepository.mark_used", new=AsyncMock()) as mark_used, \
         patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        # Background helper catches delivery failure without raising or consuming OTP
        await AuthService._send_registration_otp_background(
            to_email="worker@example.com",
            otp_code="112233",
            user_name="Worker One",
        )

    mark_used.assert_not_awaited()


async def test_resend_email_otp_uses_brevo(brevo_settings):
    user = SimpleNamespace(
        id=PydanticObjectId(),
        email="customer@example.com",
        full_name="Customer",
        is_email_verified=False,
    )
    bg = BackgroundTasks()
    cm, client = _mock_async_client(
        post_return_value=_fake_response(201, {"messageId": "<resend-1@brevo.com>"})
    )
    fresh_email_service = EmailService(provider=BrevoEmailProvider())

    with patch("app.auth.service.AuthRepository.find_user_by_email", new=AsyncMock(return_value=user)), \
         patch("app.auth.service.OTPService.resend_otp", new=AsyncMock(return_value=("778899", MagicMock()))), \
         patch("app.auth.service.email_service", fresh_email_service), \
         patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        res = await AuthService.resend_email_otp(
            ResendEmailOTPRequest(email="customer@example.com", purpose="registration"),
            background_tasks=bg,
        )
        assert len(bg.tasks) == 0

    assert "customer@example.com" in res["message"]
    assert "778899" in client.post.await_args.kwargs["json"]["htmlContent"]


async def test_verify_email_consumes_otp_and_issues_tokens():
    user = SimpleNamespace(
        id=PydanticObjectId(),
        email="customer@example.com",
        phone="9876543210",
        full_name="Customer",
        role=UserRole.CUSTOMER,
        is_active=True,
        is_email_verified=False,
        is_phone_verified=False,
        last_login=None,
        created_at=datetime.now(timezone.utc),
    )
    otp_doc = MagicMock()
    bundle = SimpleNamespace(
        response=SimpleNamespace(
            access_token="acc",
            refresh_token="ref",
            token_type="Bearer",
            expires_in=1800,
        ),
        refresh_jti="jti-1",
        refresh_token_hash="hash-1",
        refresh_expires_at=None,
    )

    with patch("app.auth.service.AuthRepository.find_user_by_email", new=AsyncMock(return_value=user)), \
         patch("app.auth.service.OTPService.validate_otp", new=AsyncMock(return_value=otp_doc)) as val_otp, \
         patch("app.auth.service.AuthService._create_token_bundle", return_value=bundle), \
         patch("app.auth.service.AuthRepository.update_email_verification", new=AsyncMock()) as upd_verify, \
         patch("app.auth.service.AuthService._store_refresh_token_bundle", new=AsyncMock()), \
         patch("app.auth.service.OTPService.consume_otp", new=AsyncMock()) as consume:
        user_resp, tokens = await AuthService.verify_email(
            VerifyEmailRequest(email="customer@example.com", code="123456")
        )

    assert user_resp.email == "customer@example.com"
    assert tokens.access_token == "acc"
    val_otp.assert_awaited_once()
    upd_verify.assert_awaited_once_with(user, True)
    consume.assert_awaited_once_with(otp_doc)


def test_settings_boots_without_smtp_config():
    cfg = Settings(
        _env_file=None,
        JWT_SECRET_KEY="a" * 64,
    )
    assert cfg.EMAIL_PROVIDER == "brevo"
    assert cfg.SENDER_NAME == "Ally"
    assert cfg.BREVO_API_KEY is None
    assert cfg.SENDER_EMAIL is None


@pytest.mark.parametrize("role", [UserRole.CUSTOMER, UserRole.WORKER])
async def test_register_and_verify_http_routes_preserve_flutter_contract(brevo_settings, role):
    user_id = PydanticObjectId()
    fake_user = SimpleNamespace(
        id=user_id,
        email=f"route_{role.value}@example.com",
        phone="9876543219",
        full_name="Route User",
        role=role,
        is_active=True,
        is_email_verified=False,
        is_phone_verified=False,
        last_login=None,
        created_at=datetime.now(timezone.utc),
    )
    cm, client = _mock_async_client(
        post_return_value=_fake_response(201, {"messageId": "<route-1@brevo.com>"})
    )
    fresh_email_service = EmailService(provider=BrevoEmailProvider())

    real_async_client = httpx.AsyncClient
    transport = httpx.ASGITransport(app=app)

    with patch("app.auth.service.AuthRepository.email_exists", new=AsyncMock(return_value=False)), \
         patch("app.auth.service.AuthRepository.phone_exists", new=AsyncMock(return_value=False)), \
         patch("app.auth.service.AuthRepository.create_user", new=AsyncMock(return_value=fake_user)), \
         patch("app.auth.service.AuthService.create_customer_profile", new=AsyncMock()), \
         patch("app.auth.service.AuthService.create_worker_profile", new=AsyncMock()), \
         patch("app.auth.service.OTPService.generate_otp", new=AsyncMock(return_value=("246810", MagicMock()))), \
         patch("app.auth.service.email_service", fresh_email_service), \
         patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        async with real_async_client(transport=transport, base_url="http://test") as api:
            resp = await api.post(
                "/api/v1/auth/register",
                json={
                    "email": fake_user.email,
                    "phone": "9876543219",
                    "password": "StrongPassword123!",
                    "first_name": "Route",
                    "last_name": "User",
                    "role": role.value,
                },
            )

    assert resp.status_code == 201
    body = resp.json()
    assert body["success"] is True
    assert body["data"]["email"] == fake_user.email
    assert body["data"]["registration_status"] == "pending_email_verification"
    assert body["data"]["email_delivery_status"] == "sent"
    assert body["data"]["user"]["role"] == role.value
    client.post.assert_awaited_once()
    assert "246810" in client.post.await_args.kwargs["json"]["htmlContent"]



# ---------------------------------------------------------------------------
# Email delivery failures are visible to the user (except password reset)
# ---------------------------------------------------------------------------

def _failing_email_service():
    return EmailService(provider=BrevoEmailProvider())


async def test_resend_email_otp_reports_delivery_failure(brevo_settings):
    user = SimpleNamespace(
        id=PydanticObjectId(), email="customer@example.com", full_name="Customer", is_email_verified=False
    )
    cm, _ = _mock_async_client(
        post_return_value=_fake_response(401, {"code": "unauthorized", "message": "Invalid API key"})
    )
    for purpose in ("registration", "login", "email_verification"):
        with patch("app.auth.service.AuthRepository.find_user_by_email", new=AsyncMock(return_value=user)), \
             patch("app.auth.service.OTPService.resend_otp", new=AsyncMock(return_value=("778899", MagicMock()))), \
             patch("app.auth.service.email_service", _failing_email_service()), \
             patch("app.email.provider.httpx.AsyncClient", return_value=cm):
            with pytest.raises(AppException) as exc:
                await AuthService.resend_email_otp(
                    ResendEmailOTPRequest(email="customer@example.com", purpose=purpose),
                    background_tasks=BackgroundTasks(),
                )
        assert exc.value.error_code == "EMAIL_DELIVERY_FAILED"
        assert exc.value.status_code == 503
        assert "test-brevo-secret-key" not in exc.value.message


async def test_resend_password_reset_stays_silent_on_delivery_failure(brevo_settings):
    user = SimpleNamespace(
        id=PydanticObjectId(), email="customer@example.com", full_name="Customer", is_email_verified=True
    )
    bg = BackgroundTasks()
    cm, _ = _mock_async_client(
        post_return_value=_fake_response(401, {"code": "unauthorized", "message": "Invalid API key"})
    )
    with patch("app.auth.service.AuthRepository.find_user_by_email", new=AsyncMock(return_value=user)), \
         patch("app.auth.service.OTPService.resend_otp", new=AsyncMock(return_value=("778899", MagicMock()))), \
         patch("app.auth.service.email_service", _failing_email_service()), \
         patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        res = await AuthService.resend_email_otp(
            ResendEmailOTPRequest(email="customer@example.com", purpose="password_reset"),
            background_tasks=bg,
        )
        assert len(bg.tasks) == 1
        await bg()  # delivery fails inside the background task; nothing is raised

    assert "customer@example.com" in res["message"]


async def test_register_reports_failed_email_delivery_but_keeps_account(brevo_settings):
    fake_user = SimpleNamespace(
        id=PydanticObjectId(), email="fail@example.com", phone="9876543210", full_name="Test User",
        role=UserRole.CUSTOMER, is_active=True, is_email_verified=False, is_phone_verified=False,
        last_login=None, created_at=datetime.now(timezone.utc),
    )
    payload = RegisterRequest(
        email=fake_user.email, phone="9876543210", password="StrongPassword123!",
        first_name="Test", last_name="User", role=UserRole.CUSTOMER,
    )
    cm, _ = _mock_async_client(
        post_return_value=_fake_response(401, {"code": "unauthorized", "message": "Invalid API key"})
    )
    with patch("app.auth.service.AuthRepository.email_exists", new=AsyncMock(return_value=False)), \
         patch("app.auth.service.AuthRepository.phone_exists", new=AsyncMock(return_value=False)), \
         patch("app.auth.service.AuthRepository.create_user", new=AsyncMock(return_value=fake_user)), \
         patch("app.auth.service.AuthService.create_customer_profile", new=AsyncMock()), \
         patch("app.auth.service.AuthService._rollback_registration", new=AsyncMock()) as rollback, \
         patch("app.auth.service.OTPService.generate_otp", new=AsyncMock(return_value=("654321", MagicMock()))), \
         patch("app.auth.service.email_service", _failing_email_service()), \
         patch("app.email.provider.httpx.AsyncClient", return_value=cm):
        _, info = await AuthService.register(payload, background_tasks=BackgroundTasks())

    rollback.assert_not_awaited()
    assert info["email_delivery_status"] == "failed"
    assert "couldn't send" in info["message"]

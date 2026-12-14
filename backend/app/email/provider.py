"""
Email Provider Abstraction & Brevo Transactional Email REST API Implementation.

Architecture:
    - BaseEmailProvider: Abstract Base Class (ABC) defining the provider contract.
    - BrevoEmailProvider: Async HTTPS provider calling POST https://api.brevo.com/v3/smtp/email
      via httpx.AsyncClient (outbound HTTPS port 443, Render Free Tier compatible).
    - Factory function get_email_provider() resolves configured provider.
"""

from abc import ABC, abstractmethod
import logging
from typing import Any

import httpx

from app.core.config import settings
from app.email.exceptions import EmailProviderConfigException, EmailSendFailedException

logger = logging.getLogger(__name__)

BREVO_TRANSACTIONAL_EMAIL_URL = "https://api.brevo.com/v3/smtp/email"
BREVO_REQUEST_TIMEOUT_SECONDS = 15.0


class BaseEmailProvider(ABC):
    """Abstract interface for all email delivery providers."""

    @abstractmethod
    async def send_email(
        self,
        to_email: str,
        subject: str,
        html_content: str,
        text_content: str | None = None,
        attachments: list[dict[str, Any]] | None = None,
    ) -> bool:
        """
        Send an email message asynchronously.

        Args:
            to_email: Target recipient email address.
            subject: Email subject header.
            html_content: HTML message body.
            text_content: Plain-text fallback message body.
            attachments: Optional list of file attachments.

        Returns:
            True if accepted for delivery by the provider.

        Raises:
            EmailSendFailedException: Delivery failure.
            EmailProviderConfigException: Missing or invalid provider credentials/sender.
        """
        pass


class BrevoEmailProvider(BaseEmailProvider):
    """
    Async Brevo Transactional Email REST API provider using httpx over HTTPS (port 443).
    """

    def __init__(
        self,
        api_key: str | None = None,
        sender_email: str | None = None,
        sender_name: str | None = None,
        timeout_seconds: float = BREVO_REQUEST_TIMEOUT_SECONDS,
    ) -> None:
        self._explicit_api_key = api_key
        self._explicit_sender_email = sender_email
        self._explicit_sender_name = sender_name
        self.timeout_seconds = timeout_seconds

    def _resolve_credentials(self) -> tuple[str, str, str]:
        """Resolve and validate Brevo API key, sender email, and sender name."""
        raw_api_key = (
            self._explicit_api_key
            if self._explicit_api_key is not None
            else (settings.BREVO_API_KEY.get_secret_value() if settings.BREVO_API_KEY else "")
        )
        raw_sender_email = (
            self._explicit_sender_email
            if self._explicit_sender_email is not None
            else (settings.SENDER_EMAIL or "")
        )
        raw_sender_name = (
            self._explicit_sender_name
            if self._explicit_sender_name is not None
            else (settings.SENDER_NAME or "MyApp")
        )

        api_key = raw_api_key.strip()
        sender_email = raw_sender_email.strip()
        sender_name = raw_sender_name.strip() or "MyApp"

        if not api_key or not sender_email:
            raise EmailProviderConfigException(
                message="BREVO_API_KEY and SENDER_EMAIL must be configured for email delivery."
            )

        return api_key, sender_email, sender_name

    @staticmethod
    def _parse_brevo_error(response: httpx.Response) -> tuple[str, str]:
        """Extract sanitized error code and message from a Brevo JSON error response."""
        try:
            body = response.json()
            if isinstance(body, dict):
                code = str(body.get("code") or "").strip()
                message = str(body.get("message") or "").strip()
                return code, message
        except Exception:
            pass
        return "", ""

    async def send_email(
        self,
        to_email: str,
        subject: str,
        html_content: str,
        text_content: str | None = None,
        attachments: list[dict[str, Any]] | None = None,
    ) -> bool:
        """
        Send a transactional email via Brevo REST API (POST https://api.brevo.com/v3/smtp/email).
        """
        api_key, sender_email, sender_name = self._resolve_credentials()

        recipient = (to_email or "").strip()
        if not recipient or "@" not in recipient:
            logger.error("Invalid recipient email provided for Brevo delivery")
            raise EmailSendFailedException(
                message="Invalid recipient email address.",
                status_code=400,
            )

        plain_text = text_content or "Please view this email in an HTML-compatible client."

        headers = {
            "api-key": api_key,
            "Content-Type": "application/json",
            "Accept": "application/json",
        }
        payload: dict[str, Any] = {
            "sender": {
                "name": sender_name,
                "email": sender_email,
            },
            "to": [{"email": recipient}],
            "subject": subject,
            "htmlContent": html_content,
            "textContent": plain_text,
        }
        if attachments:
            payload["attachment"] = attachments

        try:
            async with httpx.AsyncClient(timeout=self.timeout_seconds) as client:
                response = await client.post(
                    BREVO_TRANSACTIONAL_EMAIL_URL,
                    headers=headers,
                    json=payload,
                )
        except httpx.TimeoutException:
            logger.error("Brevo email delivery timed out for recipient %s", recipient)
            raise EmailSendFailedException(
                message="Email delivery request timed out. Please try again later.",
                status_code=504,
            )
        except httpx.RequestError as exc:
            logger.error(
                "Brevo network connection failure for recipient %s: %s",
                recipient,
                type(exc).__name__,
            )
            raise EmailSendFailedException(
                message="Unable to connect to the email delivery service. Please try again later.",
                status_code=503,
            )

        if 200 <= response.status_code < 300:
            logger.info(
                "Brevo email accepted for delivery to %s (status=%s)",
                recipient,
                response.status_code,
            )
            return True

        error_code, error_message = self._parse_brevo_error(response)
        lower_code = error_code.lower()
        lower_msg = error_message.lower()

        logger.error(
            "Brevo rejected email to %s (status=%s, code=%s)",
            recipient,
            response.status_code,
            error_code or "unknown",
        )

        if response.status_code == 401:
            raise EmailProviderConfigException(
                message="Email provider authentication failed."
            )

        if response.status_code == 403:
            raise EmailProviderConfigException(
                message="Email provider rejected sender authorization."
            )

        if response.status_code == 429:
            raise EmailSendFailedException(
                message="Email delivery rate limit exceeded. Please try again later.",
                status_code=429,
            )

        if response.status_code == 400:
            if "sender" in lower_msg or "sender" in lower_code or "unverified" in lower_msg:
                raise EmailProviderConfigException(
                    message="Configured sender email is invalid or not verified with the email provider."
                )
            if (
                "recipient" in lower_msg
                or "invalid_parameter" in lower_code
                or "to" in lower_msg
                or "email" in lower_msg
            ):
                raise EmailSendFailedException(
                    message="Recipient email address was rejected by the email provider.",
                    status_code=400,
                )
            raise EmailSendFailedException(
                message="Email request was rejected by the email provider.",
                status_code=502,
            )

        raise EmailSendFailedException(
            message=f"Failed to send email to {recipient} due to an upstream provider error.",
            status_code=502,
        )


def get_email_provider() -> BaseEmailProvider:
    """
    Factory function resolving configured email provider.
    Uses BrevoEmailProvider over HTTPS REST API.
    """
    return BrevoEmailProvider()

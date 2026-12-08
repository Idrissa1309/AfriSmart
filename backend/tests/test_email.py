import json

import httpx
import pytest

from app.core.config import settings
from app.core.email import (
    RESEND_EMAILS_URL,
    EmailDeliveryError,
    send_account_deletion_email,
    send_email_verification_email,
    send_password_reset_email,
)


@pytest.mark.asyncio
async def test_password_reset_email_uses_resend_api(monkeypatch):
    requests = []
    monkeypatch.setattr(settings, "resend_api_key", "re_test_secret")
    monkeypatch.setattr(settings, "email_from", "AfriSmart <noreply@example.invalid>")

    def handler(request):
        requests.append(request)
        return httpx.Response(200, json={"id": "email_123"})

    await send_password_reset_email(
        "user@example.invalid",
        "reset-token",
        transport=httpx.MockTransport(handler),
    )

    request = requests[0]
    payload = json.loads(request.content)
    assert str(request.url) == RESEND_EMAILS_URL
    assert request.headers["Authorization"] == "Bearer re_test_secret"
    assert payload["from"] == "AfriSmart <noreply@example.invalid>"
    assert payload["to"] == ["user@example.invalid"]
    assert "reset-token" in payload["text"]


@pytest.mark.asyncio
async def test_password_reset_email_reports_resend_failure(monkeypatch):
    monkeypatch.setattr(settings, "resend_api_key", "re_test_secret")
    monkeypatch.setattr(settings, "email_from", "AfriSmart <noreply@example.invalid>")

    def handler(_request):
        return httpx.Response(401, json={"message": "unauthorized"})

    with pytest.raises(EmailDeliveryError):
        await send_password_reset_email(
            "user@example.invalid",
            "reset-token",
            transport=httpx.MockTransport(handler),
        )


@pytest.mark.asyncio
async def test_email_verification_uses_resend_api(monkeypatch):
    requests = []
    monkeypatch.setattr(settings, "resend_api_key", "re_test_secret")
    monkeypatch.setattr(settings, "email_from", "AfriSmart <noreply@example.invalid>")
    monkeypatch.setattr(settings, "email_verification_token_expire_minutes", 15)

    def handler(request):
        requests.append(request)
        return httpx.Response(200, json={"id": "email_456"})

    await send_email_verification_email(
        "user@example.invalid",
        "123456",
        transport=httpx.MockTransport(handler),
    )

    payload = json.loads(requests[0].content)
    assert str(requests[0].url) == RESEND_EMAILS_URL
    assert payload["to"] == ["user@example.invalid"]
    assert payload["subject"] == "Vérification de votre adresse email AfriSmart"
    assert "123456" in payload["text"]
    assert "15 minutes" in payload["text"]


@pytest.mark.asyncio
async def test_account_deletion_email_contains_cancellation_token(monkeypatch):
    requests = []
    monkeypatch.setattr(settings, "resend_api_key", "re_test_secret")
    monkeypatch.setattr(settings, "email_from", "AfriSmart <noreply@example.invalid>")

    def handler(request):
        requests.append(request)
        return httpx.Response(200, json={"id": "email_delete"})

    await send_account_deletion_email(
        "user@example.invalid",
        "one-time-cancellation-code",
        transport=httpx.MockTransport(handler),
    )

    payload = json.loads(requests[0].content)
    assert payload["to"] == ["user@example.invalid"]
    assert "7 jours" in payload["text"]
    assert "one-time-cancellation-code" in payload["text"]

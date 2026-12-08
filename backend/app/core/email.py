"""Email delivery via the Resend HTTP API."""

from __future__ import annotations

import httpx

from app.core.config import settings

RESEND_EMAILS_URL = "https://api.resend.com/emails"


class EmailDeliveryError(Exception):
    """Raised when Resend cannot accept an email for delivery."""

    def __init__(
        self,
        message: str,
        *,
        failure_type: str,
        status_code: int | None = None,
    ) -> None:
        self.failure_type = failure_type
        self.status_code = status_code
        super().__init__(message)


async def send_password_reset_email(
    recipient: str,
    token: str,
    *,
    transport: httpx.AsyncBaseTransport | None = None,
) -> None:
    payload = {
        "from": settings.email_from,
        "to": [recipient],
        "subject": "Réinitialisation de votre mot de passe AfriSmart",
        "text": (
            "Vous avez demandé la réinitialisation du mot de passe de votre compte AfriSmart.\n\n"
            f"Votre code de réinitialisation : {token}\n\n"
            f"Ce code est valable {settings.password_reset_token_expire_minutes} minutes. "
            "Saisissez-le dans l’écran de réinitialisation de l’application AfriSmart. "
            "Si vous n’êtes pas à l’origine de cette demande, ignorez cet email."
        ),
    }

    await _send_email(payload, transport=transport)


async def send_email_verification_email(
    recipient: str,
    code: str,
    *,
    transport: httpx.AsyncBaseTransport | None = None,
) -> None:
    payload = {
        "from": settings.email_from,
        "to": [recipient],
        "subject": "Vérification de votre adresse email AfriSmart",
        "text": (
            "Vous avez demandé à vérifier l'adresse email de votre compte AfriSmart.\n\n"
            f"Votre code de vérification : {code}\n\n"
            f"Ce code est valable {settings.email_verification_token_expire_minutes} minutes. "
            "Saisissez-le dans votre profil AfriSmart. "
            "Si vous n'êtes pas à l'origine de cette demande, ignorez cet email."
        ),
    }

    await _send_email(payload, transport=transport)


async def send_account_deletion_email(
    recipient: str,
    token: str,
    *,
    transport: httpx.AsyncBaseTransport | None = None,
) -> None:
    payload = {
        "from": settings.email_from,
        "to": [recipient],
        "subject": "Demande de suppression de votre compte AfriSmart",
        "text": (
            "Votre compte AfriSmart est désactivé et sa suppression définitive est "
            "prévue dans 7 jours.\n\n"
            "Pour annuler cette demande, saisissez ce code dans l’écran de connexion :\n"
            f"{token}\n\n"
            "Si vous n'êtes pas à l'origine de cette demande, utilisez immédiatement "
            "ce code pour la révoquer."
        ),
    }

    await _send_email(payload, transport=transport)


async def _send_email(
    payload: dict[str, object],
    *,
    transport: httpx.AsyncBaseTransport | None,
) -> None:
    try:
        async with httpx.AsyncClient(
            timeout=settings.resend_timeout_seconds,
            transport=transport,
        ) as client:
            response = await client.post(
                RESEND_EMAILS_URL,
                headers={"Authorization": f"Bearer {settings.resend_api_key}"},
                json=payload,
            )
            response.raise_for_status()
    except httpx.HTTPStatusError as exc:
        raise EmailDeliveryError(
            "Resend rejected the email",
            failure_type=type(exc).__name__,
            status_code=exc.response.status_code,
        ) from exc
    except (httpx.TimeoutException, httpx.RequestError, httpx.InvalidURL) as exc:
        raise EmailDeliveryError(
            "Resend could not accept the email",
            failure_type=type(exc).__name__,
        ) from exc

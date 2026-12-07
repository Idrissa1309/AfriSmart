import pytest
from sqlalchemy import select

from app.core.config import settings
from app.core.email import EmailDeliveryError
from app.modules.auth import service
from app.models.user import User

API = "/api/v1/auth"


async def register_user(client, email="moussa@example.sn", password="Passw0rd!2026", **overrides):
    payload = {
        "full_name": "Moussa Diop",
        "email": email,
        "password": password,
        "accept_terms": True,
    }
    payload.update(overrides)
    response = await client.post(f"{API}/register", json=payload)
    assert response.status_code == 201, response.text
    return response.json()


async def login(client, identifier="moussa@example.sn", password="Passw0rd!2026", **extra):
    body = {"identifier": identifier, "password": password}
    body.update(extra)
    return await client.post(f"{API}/login", json=body)


def auth_header(tokens: dict) -> dict:
    return {"Authorization": f"Bearer {tokens['access_token']}"}


async def verify_email(client, email: str) -> dict:
    tokens = (await login(client, identifier=email)).json()
    headers = auth_header(tokens)
    requested = await client.post(
        f"{API}/email/verification/request",
        headers=headers,
    )
    assert requested.status_code == 200, requested.text
    code = requested.json()["dev_code"]
    confirmed = await client.post(
        f"{API}/email/verification/confirm",
        headers=headers,
        json={"code": code},
    )
    assert confirmed.status_code == 200, confirmed.text
    assert confirmed.json()["email_verified"] is True
    return confirmed.json()


@pytest.mark.asyncio
async def test_register_login_me_refresh_logout(client):
    user = await register_user(client)
    assert user["full_name"] == "Moussa Diop"
    assert user["roles"] == ["user"]
    assert user["email"] == "moussa@example.sn"
    assert user["email_verified"] is False

    login_resp = await login(client)
    assert login_resp.status_code == 200, login_resp.text
    tokens = login_resp.json()
    assert tokens["access_token"] and tokens["refresh_token"]

    me = await client.get("/api/v1/users/me", headers=auth_header(tokens))
    assert me.status_code == 200
    assert me.json()["id"] == user["id"]
    assert me.json()["roles"] == ["user"]

    refresh_resp = await client.post(f"{API}/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert refresh_resp.status_code == 200
    new_tokens = refresh_resp.json()
    assert new_tokens["refresh_token"] != tokens["refresh_token"]

    # Ancien refresh révoqué par rotation
    old_refresh = await client.post(f"{API}/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert old_refresh.status_code == 401

    logout_resp = await client.post(f"{API}/logout", json={"refresh_token": new_tokens["refresh_token"]})
    assert logout_resp.status_code == 204
    after_logout = await client.post(f"{API}/refresh", json={"refresh_token": new_tokens["refresh_token"]})
    assert after_logout.status_code == 401


@pytest.mark.asyncio
async def test_register_requires_email_or_phone(client):
    resp = await client.post(
        f"{API}/register",
        json={"full_name": "Sans Contact", "password": "Passw0rd!2026", "accept_terms": True},
    )
    assert resp.status_code == 422


@pytest.mark.asyncio
async def test_register_requires_terms_acceptance(client):
    resp = await client.post(
        f"{API}/register",
        json={
            "full_name": "Sans Consentement",
            "email": "consent@example.sn",
            "password": "Passw0rd!2026",
            "accept_terms": False,
        },
    )
    assert resp.status_code == 422


@pytest.mark.asyncio
async def test_email_verification_code_verifies_email_once(client):
    user = await register_user(client, email="verify@example.sn")
    tokens = (await login(client, identifier="verify@example.sn")).json()
    headers = auth_header(tokens)

    forgot = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "verify@example.sn"},
    )
    assert forgot.status_code == 200
    assert "dev_token" not in forgot.json()

    request = await client.post(
        f"{API}/email/verification/request",
        headers=headers,
    )
    assert request.status_code == 200
    code = request.json()["dev_code"]
    assert len(code) == 6
    assert code.isdigit()

    wrong_code = "000000" if code != "000000" else "000001"
    invalid = await client.post(
        f"{API}/email/verification/confirm",
        headers=headers,
        json={"code": wrong_code},
    )
    assert invalid.status_code == 422

    confirmed = await client.post(
        f"{API}/email/verification/confirm",
        headers=headers,
        json={"code": code},
    )
    assert confirmed.status_code == 200, confirmed.text
    assert confirmed.json()["email_verified"] is True

    forgot_verified = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "verify@example.sn"},
    )
    assert forgot_verified.status_code == 200
    assert forgot_verified.json()["dev_token"]
    assert user["email_verified"] is False


@pytest.mark.asyncio
async def test_email_verification_request_is_rate_limited(client, monkeypatch):
    monkeypatch.setattr(settings, "email_verification_rate_limit_attempts", 1)
    user = await register_user(client, email="verify-limit@example.sn")
    tokens = (await login(client, identifier="verify-limit@example.sn")).json()
    headers = auth_header(tokens)

    first = await client.post(f"{API}/email/verification/request", headers=headers)
    second = await client.post(f"{API}/email/verification/request", headers=headers)

    assert first.status_code == 200, first.text
    assert user["email_verified"] is False
    assert second.status_code == 429


@pytest.mark.asyncio
async def test_email_verification_is_sent_in_staging_without_returning_code(
    client,
    monkeypatch,
):
    await register_user(client, email="verify-staging@example.sn")
    tokens = (await login(client, identifier="verify-staging@example.sn")).json()
    monkeypatch.setattr(settings, "environment", "staging")
    sent = []

    async def fake_send_email_verification(recipient, code):
        sent.append((recipient, code))

    monkeypatch.setattr(
        "app.modules.auth.service.send_email_verification_email",
        fake_send_email_verification,
    )
    request = await client.post(
        f"{API}/email/verification/request",
        headers=auth_header(tokens),
    )

    assert request.status_code == 200
    assert "dev_code" not in request.json()
    assert sent[0][0] == "verify-staging@example.sn"
    assert len(sent[0][1]) == 6
    assert sent[0][1].isdigit()


@pytest.mark.asyncio
async def test_email_verification_confirmation_is_rate_limited(client, monkeypatch):
    monkeypatch.setattr(settings, "email_verification_submission_rate_limit_attempts", 1)
    await register_user(client, email="verify-submit-limit@example.sn")
    tokens = (await login(client, identifier="verify-submit-limit@example.sn")).json()
    headers = auth_header(tokens)
    request = await client.post(f"{API}/email/verification/request", headers=headers)
    code = request.json()["dev_code"]

    invalid = await client.post(
        f"{API}/email/verification/confirm",
        headers=headers,
        json={"code": "000000" if code != "000000" else "000001"},
    )
    limited = await client.post(
        f"{API}/email/verification/confirm",
        headers=headers,
        json={"code": code},
    )

    assert invalid.status_code == 422
    assert limited.status_code == 429


@pytest.mark.asyncio
async def test_duplicate_email_conflict(client):
    await register_user(client, email="double@example.sn")
    resp = await client.post(
        f"{API}/register",
        json={
            "full_name": "Double Compte",
            "email": "double@example.sn",
            "password": "Passw0rd!2026",
            "accept_terms": True,
        },
    )
    assert resp.status_code == 409
    body = resp.json()
    assert body["code"] == "CONFLICT"
    assert body["request_id"]


@pytest.mark.asyncio
async def test_login_wrong_password_and_missing_user(client):
    await register_user(client, email="errone@example.sn")
    bad_password = await login(client, password="Mauvais!123")
    assert bad_password.status_code == 401
    assert bad_password.json()["code"] == "AUTH"

    unknown = await login(client, identifier="inconnu@example.sn")
    assert unknown.status_code == 401


@pytest.mark.asyncio
async def test_google_oauth_registers_and_reuses_the_verified_identity(
    client, db_session, monkeypatch
):
    monkeypatch.setattr(settings, "google_oauth_client_id", "google-web-client-id")
    monkeypatch.setattr(
        service,
        "_verify_google_id_token",
        lambda _: service.GoogleIdentity(
            subject="google-sub-123",
            email="google-user@example.sn",
            full_name="Google User",
        ),
    )

    created = await client.post(
        f"{API}/google",
        json={"id_token": "a.valid.google.id.token", "accept_terms": True},
    )
    assert created.status_code == 200, created.text
    tokens = created.json()

    profile = await client.get(
        "/api/v1/users/me",
        headers=auth_header(tokens),
    )
    assert profile.status_code == 200
    assert profile.json()["email"] == "google-user@example.sn"
    assert profile.json()["email_verified"] is True
    assert profile.json()["full_name"] == "Google User"

    user_result = await db_session.execute(
        select(User).where(User.email == "google-user@example.sn")
    )
    user = user_result.scalar_one()
    assert user.google_subject == "google-sub-123"
    assert user.password_hash is None
    assert user.email_verified_at is not None

    signed_in = await client.post(
        f"{API}/google",
        json={"id_token": "a.valid.google.id.token", "accept_terms": False},
    )
    assert signed_in.status_code == 200, signed_in.text
    assert signed_in.json()["session_id"] != tokens["session_id"]


@pytest.mark.asyncio
async def test_google_oauth_requires_terms_for_new_accounts(client, monkeypatch):
    monkeypatch.setattr(settings, "google_oauth_client_id", "google-web-client-id")
    monkeypatch.setattr(
        service,
        "_verify_google_id_token",
        lambda _: service.GoogleIdentity(
            subject="google-sub-terms",
            email="google-terms@example.sn",
            full_name="Google Terms",
        ),
    )

    response = await client.post(
        f"{API}/google",
        json={"id_token": "a.valid.google.id.token", "accept_terms": False},
    )
    assert response.status_code == 422
    assert "conditions" in response.json()["message"]


@pytest.mark.asyncio
async def test_google_oauth_does_not_link_existing_email_automatically(
    client, monkeypatch
):
    await register_user(client, email="existing-google@example.sn")
    monkeypatch.setattr(settings, "google_oauth_client_id", "google-web-client-id")
    monkeypatch.setattr(
        service,
        "_verify_google_id_token",
        lambda _: service.GoogleIdentity(
            subject="unlinked-google-sub",
            email="existing-google@example.sn",
            full_name="Existing User",
        ),
    )

    response = await client.post(
        f"{API}/google",
        json={"id_token": "a.valid.google.id.token", "accept_terms": True},
    )
    assert response.status_code == 409
    assert response.json()["code"] == "CONFLICT"


@pytest.mark.asyncio
async def test_google_oauth_rejects_unverified_id_tokens(client, monkeypatch):
    monkeypatch.setattr(settings, "google_oauth_client_id", "google-web-client-id")

    def reject_token(_):
        raise ValueError("email not verified")

    monkeypatch.setattr(service, "_verify_google_id_token", reject_token)
    response = await client.post(
        f"{API}/google",
        json={"id_token": "an.invalid.google.id.token", "accept_terms": True},
    )
    assert response.status_code == 401
    assert response.json()["code"] == "AUTH"


def test_google_id_token_verification_checks_audience_and_verified_email(monkeypatch):
    seen = {}

    def verify(token, request, audience):
        seen.update(token=token, request=request, audience=audience)
        return {
            "sub": "verified-sub",
            "email": "Verified@Example.sn",
            "email_verified": True,
            "name": "Verified User",
        }

    monkeypatch.setattr(settings, "google_oauth_client_id", "expected-client-id")
    monkeypatch.setattr(service, "verify_oauth2_token", verify)

    identity = service._verify_google_id_token("signed.id.token")

    assert identity == service.GoogleIdentity(
        subject="verified-sub",
        email="verified@example.sn",
        full_name="Verified User",
    )
    assert seen["token"] == "signed.id.token"
    assert seen["audience"] == "expected-client-id"


@pytest.mark.asyncio
async def test_google_oauth_requires_server_configuration(client, monkeypatch):
    monkeypatch.setattr(settings, "google_oauth_client_id", "")
    response = await client.post(
        f"{API}/google",
        json={"id_token": "a.valid.google.id.token", "accept_terms": True},
    )
    assert response.status_code == 503
    assert response.json()["code"] == "OAUTH_UNAVAILABLE"


@pytest.mark.asyncio
async def test_failed_logins_accumulate_until_success(client, monkeypatch):
    monkeypatch.setattr(settings, "login_rate_limit_attempts", 2)
    monkeypatch.setattr(settings, "login_rate_limit_window_seconds", 3600)
    await register_user(client, email="login-limit@example.sn")

    first = await login(client, identifier="login-limit@example.sn", password="bad")
    second = await login(client, identifier="login-limit@example.sn", password="bad")
    blocked = await login(client, identifier="login-limit@example.sn", password="bad")

    assert first.status_code == 401
    assert second.status_code == 401
    assert blocked.status_code == 429


@pytest.mark.asyncio
async def test_registration_is_rate_limited_by_ip(client, monkeypatch):
    monkeypatch.setattr(settings, "registration_rate_limit_attempts", 1)

    await register_user(client, email="registration-limit-one@example.sn")
    blocked = await client.post(
        f"{API}/register",
        json={
            "full_name": "Compte suivant",
            "email": "registration-limit-two@example.sn",
            "password": "Passw0rd!2026",
            "accept_terms": True,
        },
    )

    assert blocked.status_code == 429


@pytest.mark.asyncio
async def test_password_reset_requests_are_rate_limited_by_ip(client, monkeypatch):
    monkeypatch.setattr(settings, "password_reset_rate_limit_attempts", 1)

    first = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "unknown-one@example.sn"},
    )
    blocked = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "unknown-two@example.sn"},
    )

    assert first.status_code == 200
    assert blocked.status_code == 429


@pytest.mark.asyncio
async def test_password_reset_submissions_are_rate_limited_by_ip(client, monkeypatch):
    monkeypatch.setattr(settings, "password_reset_submission_rate_limit_attempts", 1)
    await register_user(client, email="reset-submit-limit@example.sn")
    await verify_email(client, "reset-submit-limit@example.sn")

    forgot = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "reset-submit-limit@example.sn"},
    )
    token = forgot.json()["dev_token"]
    first = await client.post(
        f"{API}/password/reset",
        json={"token": token, "new_password": "Nouveau!2026"},
    )
    blocked = await client.post(
        f"{API}/password/reset",
        json={"token": token, "new_password": "Autre!2026"},
    )

    assert first.status_code == 204
    assert blocked.status_code == 429


@pytest.mark.asyncio
async def test_login_with_phone_identifier(client):
    user = await register_user(
        client,
        email=None,
        phone="+221771234567",
        password="Passw0rd!2026",
    )
    assert user["email_verified"] is False
    resp = await client.post(
        f"{API}/login",
        json={"identifier": "+221 77 123 45 67", "password": "Passw0rd!2026"},
    )
    assert resp.status_code == 200, resp.text
    forgot = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "+221771234567"},
    )
    assert forgot.status_code == 200
    assert "dev_token" not in forgot.json()


@pytest.mark.asyncio
async def test_forgot_and_reset_password(client):
    await register_user(client, email="reset@example.sn")
    await verify_email(client, "reset@example.sn")
    tokens = (await login(client, identifier="reset@example.sn")).json()

    forgot = await client.post(f"{API}/password/forgot", json={"identifier": "reset@example.sn"})
    assert forgot.status_code == 200
    dev_token = forgot.json()["dev_token"]
    assert dev_token

    reset = await client.post(
        f"{API}/password/reset",
        json={"token": dev_token, "new_password": "Nouveau!2026"},
    )
    assert reset.status_code == 204

    # Les sessions actives sont révoquées après reset
    old_refresh = await client.post(f"{API}/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert old_refresh.status_code == 401

    old_login = await login(client, identifier="reset@example.sn", password="Passw0rd!2026")
    assert old_login.status_code == 401
    new_login = await login(client, identifier="reset@example.sn", password="Nouveau!2026")
    assert new_login.status_code == 200


@pytest.mark.asyncio
async def test_password_reset_token_is_omitted_outside_development(client, monkeypatch):
    await register_user(client, email="reset-staging@example.sn")
    await verify_email(client, "reset-staging@example.sn")
    monkeypatch.setattr(settings, "environment", "staging")
    sent = []

    async def fake_send_password_reset_email(recipient, token):
        sent.append((recipient, token))

    monkeypatch.setattr(
        "app.modules.auth.service.send_password_reset_email",
        fake_send_password_reset_email,
    )
    forgot = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "reset-staging@example.sn"},
    )

    assert forgot.status_code == 200
    assert "dev_token" not in forgot.json()
    assert sent[0][0] == "reset-staging@example.sn"
    assert sent[0][1]


@pytest.mark.asyncio
async def test_resend_failure_keeps_generic_response_and_invalidates_token(
    client,
    monkeypatch,
):
    await register_user(client, email="resend-failure@example.sn")
    await verify_email(client, "resend-failure@example.sn")
    monkeypatch.setattr(settings, "environment", "staging")
    sent = []

    async def fail_send_password_reset_email(recipient, token):
        sent.append((recipient, token))
        raise EmailDeliveryError(
            "Resend rejected the email",
            failure_type="HTTPStatusError",
            status_code=401,
        )

    monkeypatch.setattr(
        "app.modules.auth.service.send_password_reset_email",
        fail_send_password_reset_email,
    )
    forgot = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "resend-failure@example.sn"},
    )
    reset = await client.post(
        f"{API}/password/reset",
        json={"token": sent[0][1], "new_password": "Nouveau!2026"},
    )

    assert forgot.status_code == 200
    assert "dev_token" not in forgot.json()
    assert reset.status_code == 422


@pytest.mark.asyncio
async def test_me_requires_auth(client):
    resp = await client.get("/api/v1/users/me")
    assert resp.status_code == 401
    assert resp.json()["code"] == "AUTH"

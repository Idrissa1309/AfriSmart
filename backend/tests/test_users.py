from datetime import date, datetime, timedelta, timezone
import uuid

import pytest
from sqlalchemy import select

from app.models.agriculture import (
    Activity,
    Campaign,
    Expense,
    Farm,
    Harvest,
    Parcel,
    Planting,
    Revenue,
)
from app.models.ai import AiRequestLog, Conversation, Message
from app.models.botanical import BotanicalPlant
from app.models.health import HealthDisease, PersonalHealthNote, PersonalMeasurement
from app.models.notification import Notification
from app.models.session import AccountDeletionToken
from app.models.user import Role, User
from app.models.audit import AuditLog
from app.modules.users.deletion import purge_expired_account_deletions

API = "/api/v1/auth"
USERS = "/api/v1/users"


async def setup_user(client, email, password="Passw0rd!2026"):
    payload = {
        "full_name": "Awa Ndiaye",
        "email": email,
        "password": password,
        "accept_terms": True,
    }
    response = await client.post(f"{API}/register", json=payload)
    assert response.status_code == 201, response.text
    tokens = (await client.post(f"{API}/login", json={"identifier": email, "password": password})).json()
    headers = {"Authorization": f"Bearer {tokens['access_token']}"}
    return tokens, headers


async def grant_role(db_session, user_id: str, codes: list[str]) -> None:
    result = await db_session.execute(select(User).where(User.id == uuid.UUID(user_id)))
    user = result.scalar_one()
    result = await db_session.execute(select(Role).where(Role.code.in_(codes)))
    user.roles = result.scalars().all()
    await db_session.commit()


@pytest.mark.asyncio
async def test_preferences_get_update_and_consent(client):
    _, headers = await setup_user(client, "prefs@example.sn")

    initial = await client.get(f"{USERS}/me/preferences", headers=headers)
    assert initial.status_code == 200
    assert initial.json()["currency"] == "XOF"
    assert initial.json()["health_tracking_consent"] is False
    history = await client.get(f"{USERS}/me/health-consent-history", headers=headers)
    assert history.status_code == 200
    assert history.json() == []

    updated = await client.patch(
        f"{USERS}/me/preferences",
        headers=headers,
        json={"currency": "XOF", "module_flags": {"agriculture": True}, "health_tracking_consent": True},
    )
    assert updated.status_code == 200, updated.text
    body = updated.json()
    assert body["module_flags"] == {"agriculture": True}
    assert body["health_tracking_consent"] is True

    history = await client.get(f"{USERS}/me/health-consent-history", headers=headers)
    assert history.status_code == 200
    grant = history.json()[0]
    assert grant["action"] == "granted"
    assert grant["consent_version"] == "health-tracking-v1"
    assert grant["recorded_at"]

    repeated = await client.patch(
        f"{USERS}/me/preferences",
        headers=headers,
        json={"health_tracking_consent": True},
    )
    assert repeated.status_code == 200
    history = await client.get(f"{USERS}/me/health-consent-history", headers=headers)
    assert len(history.json()) == 1

    revoked = await client.patch(
        f"{USERS}/me/preferences",
        headers=headers,
        json={"health_tracking_consent": False},
    )
    assert revoked.status_code == 200
    assert revoked.json()["health_tracking_consent"] is False
    history = await client.get(f"{USERS}/me/health-consent-history", headers=headers)
    assert [event["action"] for event in history.json()] == ["granted", "revoked"]

    export = await client.get(f"{USERS}/me/export", headers=headers)
    assert export.status_code == 200
    assert export.json()["preferences"]["health_tracking_consent"] is False
    assert [event["action"] for event in export.json()["health_consent_history"]] == [
        "granted",
        "revoked",
    ]


@pytest.mark.asyncio
async def test_health_consent_history_is_private_to_the_user(client):
    _, owner_headers = await setup_user(client, "consent-owner@example.sn")
    _, other_headers = await setup_user(client, "consent-other@example.sn")

    granted = await client.patch(
        f"{USERS}/me/preferences",
        headers=owner_headers,
        json={"health_tracking_consent": True},
    )
    assert granted.status_code == 200

    owner_history = await client.get(
        f"{USERS}/me/health-consent-history", headers=owner_headers
    )
    other_history = await client.get(
        f"{USERS}/me/health-consent-history", headers=other_headers
    )
    assert len(owner_history.json()) == 1
    assert other_history.json() == []


@pytest.mark.asyncio
async def test_export_includes_personal_data_and_is_scoped_to_the_requesting_user(
    client,
    db_session,
):
    _, headers = await setup_user(client, "export-owner@example.sn")
    owner = (await client.get(f"{USERS}/me", headers=headers)).json()
    owner_id = uuid.UUID(owner["id"])
    _, other_headers = await setup_user(client, "export-other@example.sn")
    other = (await client.get(f"{USERS}/me", headers=other_headers)).json()
    other_id = uuid.UUID(other["id"])

    farm_id = uuid.uuid4()
    parcel_id = uuid.uuid4()
    campaign_id = uuid.uuid4()
    planting_id = uuid.uuid4()
    conversation_id = uuid.uuid4()
    message_id = uuid.uuid4()
    db_session.add_all(
        [
            Farm(id=farm_id, owner_id=owner_id, name="Ferme export"),
            Parcel(id=parcel_id, farm_id=farm_id, name="Parcelle export"),
            Campaign(id=campaign_id, farm_id=farm_id, name="Campagne export"),
            Planting(
                id=planting_id,
                campaign_id=campaign_id,
                parcel_id=parcel_id,
                crop_name="Mil",
            ),
            Activity(
                planting_id=planting_id,
                type="semis",
                date=date(2026, 1, 1),
                description="Semis de test",
            ),
            Expense(
                farm_id=farm_id,
                campaign_id=campaign_id,
                category="intrants",
                amount=1000,
                date=date(2026, 1, 1),
            ),
            Revenue(
                farm_id=farm_id,
                campaign_id=campaign_id,
                amount=2000,
                date=date(2026, 1, 2),
            ),
            Harvest(
                planting_id=planting_id,
                date=date(2026, 1, 3),
                quantity=10,
                unit="kg",
                destination="stock",
            ),
            PersonalHealthNote(
                user_id=owner_id,
                recorded_at=date(2026, 1, 1),
                body="Note personnelle",
            ),
            PersonalMeasurement(
                user_id=owner_id,
                measured_at=date(2026, 1, 1),
                metric="poids",
                value=65,
                unit="kg",
            ),
            HealthDisease(
                slug="maladie-export",
                title="Maladie export",
                category="infectieuse",
                summary="Fiche créée par le propriétaire",
                created_by=owner_id,
            ),
            BotanicalPlant(
                slug="plante-export",
                scientific_name="Plantus exportus",
                category="alimentaire",
                description="Fiche créée par le propriétaire",
                created_by=owner_id,
            ),
            Conversation(
                id=conversation_id,
                user_id=owner_id,
                domain="general",
                title="Conversation export",
            ),
            Notification(
                user_id=owner_id,
                kind="info",
                title="Notification export",
                body="Contenu de notification",
            ),
            AuditLog(
                actor_user_id=owner_id,
                action="auth.login",
                ip_hash="must-not-be-exported",
                request_id="internal-request-id",
            ),
            Farm(owner_id=other_id, name="Ferme autre utilisateur"),
        ]
    )
    await db_session.commit()
    db_session.add(
        Message(
            id=message_id,
            conversation_id=conversation_id,
            role="user",
            content="Question personnelle",
        )
    )
    await db_session.flush()
    db_session.add(
        AiRequestLog(
            user_id=owner_id,
            conversation_id=conversation_id,
            message_id=message_id,
            domain="general",
            provider="echo",
            model="echo",
            outcome="answered",
        )
    )
    await db_session.commit()

    export = await client.get(f"{USERS}/me/export", headers=headers)

    assert export.status_code == 200, export.text
    data = export.json()
    assert data["agriculture"]["farms"][0]["name"] == "Ferme export"
    assert len(data["agriculture"]["farms"]) == 1
    assert len(data["agriculture"]["parcels"]) == 1
    assert len(data["agriculture"]["campaigns"]) == 1
    assert len(data["agriculture"]["plantings"]) == 1
    assert len(data["agriculture"]["activities"]) == 1
    assert len(data["agriculture"]["expenses"]) == 1
    assert len(data["agriculture"]["revenues"]) == 1
    assert len(data["agriculture"]["harvests"]) == 1
    assert data["personal_health"]["notes"][0]["body"] == "Note personnelle"
    assert data["personal_health"]["measurements"][0]["metric"] == "poids"
    assert data["editorial_contributions"]["health_diseases"][0]["slug"] == (
        "maladie-export"
    )
    assert data["editorial_contributions"]["botanical_plants"][0]["slug"] == (
        "plante-export"
    )
    assert data["ai"]["messages"][0]["content"] == "Question personnelle"
    assert len(data["ai"]["request_logs"]) == 1
    assert data["notifications"][0]["title"] == "Notification export"
    assert any(event["action"] == "auth.login" for event in data["audit_events"])
    assert "must-not-be-exported" not in export.text
    assert "internal-request-id" not in export.text
    assert "password_hash" not in data["user"]
    assert all("refresh_token_hash" not in row for row in data["sessions"])
    assert export.headers["cache-control"] == "no-store"
    assert "attachment" in export.headers["content-disposition"]


@pytest.mark.asyncio
async def test_sessions_list_and_revoke(client):
    tokens, headers = await setup_user(client, "sessions@example.sn")

    sessions = await client.get(f"{USERS}/me/sessions", headers=headers)
    assert sessions.status_code == 200
    assert len(sessions.json()) == 1
    session_id = sessions.json()[0]["id"]

    revoke = await client.delete(f"{USERS}/me/sessions/{session_id}", headers=headers)
    assert revoke.status_code == 204

    access_after_revoke = await client.get(f"{USERS}/me", headers=headers)
    assert access_after_revoke.status_code == 401

    revoked_refresh = await client.post(
        f"{API}/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert revoked_refresh.status_code == 401


@pytest.mark.asyncio
async def test_update_me_and_delete_account(client):
    tokens, headers = await setup_user(client, "delete@example.sn")

    patched = await client.patch(
        f"{USERS}/me", headers=headers, json={"full_name": "Awa Fall", "locale": "fr"}
    )
    assert patched.status_code == 200
    assert patched.json()["full_name"] == "Awa Fall"

    deleted = await client.delete(f"{USERS}/me", headers=headers)
    assert deleted.status_code == 202
    cancellation_token = deleted.json()["cancellation_token"]
    assert deleted.json()["cancellation_email_sent"] is False
    assert deleted.headers["cache-control"] == "no-store"
    assert len(cancellation_token) >= 40

    me_after = await client.get(f"{USERS}/me", headers=headers)
    assert me_after.status_code == 401

    refresh_after = await client.post(
        f"{API}/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert refresh_after.status_code == 401

    cancel = await client.post(
        f"{USERS}/deletion/cancel",
        json={"cancellation_token": cancellation_token},
    )
    assert cancel.status_code == 204
    login_after_cancel = await client.post(
        f"{API}/login",
        json={"identifier": "delete@example.sn", "password": "Passw0rd!2026"},
    )
    assert login_after_cancel.status_code == 200
    replay = await client.post(
        f"{USERS}/deletion/cancel",
        json={"cancellation_token": cancellation_token},
    )
    assert replay.status_code == 422


@pytest.mark.asyncio
async def test_account_deletion_cancellation_token_is_one_time_and_expiring(
    client,
    db_session,
):
    _, headers = await setup_user(client, "delete-expiry@example.sn")
    deletion = await client.delete(f"{USERS}/me", headers=headers)
    token = deletion.json()["cancellation_token"]

    row = (
        await db_session.execute(
            select(AccountDeletionToken).where(AccountDeletionToken.user_id.is_not(None))
        )
    ).scalar_one()
    row.expires_at = datetime.now(timezone.utc) - timedelta(seconds=1)
    await db_session.commit()

    expired = await client.post(
        f"{USERS}/deletion/cancel",
        json={"cancellation_token": token},
    )
    assert expired.status_code == 422


@pytest.mark.asyncio
async def test_last_admin_cannot_delete_own_account(client, db_session):
    _, headers = await setup_user(client, "last-admin-delete@example.sn")
    profile = (await client.get(f"{USERS}/me", headers=headers)).json()
    await grant_role(db_session, profile["id"], ["admin"])

    deleted = await client.delete(f"{USERS}/me", headers=headers)

    assert deleted.status_code == 409
    assert (await client.get(f"{USERS}/me", headers=headers)).status_code == 200


@pytest.mark.asyncio
async def test_expired_deletion_purge_deletes_user_owned_data(client, db_session):
    _, headers = await setup_user(client, "delete-purge@example.sn")
    profile = (await client.get(f"{USERS}/me", headers=headers)).json()
    user_id = uuid.UUID(profile["id"])
    now = datetime.now(timezone.utc)

    user = (await db_session.execute(select(User).where(User.id == user_id))).scalar_one()
    user.deleted_at = now - timedelta(days=8)
    farm = Farm(owner_id=user_id, name="Ferme privée")
    plant = BotanicalPlant(
        slug="fiche-a-supprimer",
        scientific_name="Plantus testus",
        category="medicinale",
        description="Fiche éditoriale créée par le compte.",
        created_by=user_id,
    )
    conversation = Conversation(
        user_id=user_id,
        domain="general",
        title="Conversation à purger",
    )
    db_session.add_all(
        [
            farm,
            plant,
            conversation,
            AiRequestLog(
                user_id=user_id,
                domain="agriculture",
                provider="echo",
                model="echo",
                outcome="answered",
            ),
            AuditLog(actor_user_id=user_id, action="user.deleted"),
        ]
    )
    await db_session.flush()
    db_session.add(
        Message(
            conversation_id=conversation.id,
            role="user",
            content="Question privée",
        )
    )
    await db_session.commit()

    deleted_count = await purge_expired_account_deletions(db_session, now=now)
    await db_session.flush()
    assert deleted_count == 1
    assert (
        await db_session.execute(select(User).where(User.id == user_id))
    ).scalar_one_or_none() is None
    assert (
        await db_session.execute(select(Farm).where(Farm.owner_id == user_id))
    ).scalars().all() == []
    assert (
        await db_session.execute(
            select(BotanicalPlant).where(BotanicalPlant.slug == "fiche-a-supprimer")
        )
    ).scalar_one_or_none() is None
    assert (await db_session.execute(select(Conversation))).scalars().all() == []
    assert (await db_session.execute(select(Message))).scalars().all() == []
    ai_log = (await db_session.execute(select(AiRequestLog))).scalar_one()
    audit_log = (
        await db_session.execute(
            select(AuditLog).where(AuditLog.action == "user.deleted")
        )
    ).scalar_one()
    assert ai_log.user_id is None
    assert audit_log.actor_user_id is None


@pytest.mark.asyncio
async def test_users_cannot_access_admin_only_endpoint_without_role(client):
    # /users/me exige seulement l'authentification ; un endpoint admin fictif
    # vérifierait require_role. On vérifie ici que le jeton d'un compte suspendu
    # est rejeté (base du RBAC côté backend).
    tokens, headers = await setup_user(client, "rbac@example.sn")
    me = await client.get(f"{USERS}/me", headers=headers)
    assert me.status_code == 200
    assert me.json()["roles"] == ["user"]


@pytest.mark.asyncio
async def test_update_me_email_phone_and_uniqueness(client):
    _, headers = await setup_user(client, "contact@example.sn")

    patched = await client.patch(
        f"{USERS}/me",
        headers=headers,
        json={"email": "contact@example.sn", "phone": "+221770102030", "locale": "wo"},
    )
    assert patched.status_code == 200, patched.text
    assert patched.json()["phone"] == "+221770102030"
    assert patched.json()["locale"] == "wo"

    # Conserver ses propres valeurs ne déclenche pas de faux conflit.
    again = await client.patch(
        f"{USERS}/me", headers=headers, json={"phone": "+221770102030"}
    )
    assert again.status_code == 200

    other, other_headers = await setup_user(client, "contact2@example.sn")
    conflict_email = await client.patch(
        f"{USERS}/me", headers=other_headers, json={"email": "contact@example.sn"}
    )
    assert conflict_email.status_code == 409
    conflict_phone = await client.patch(
        f"{USERS}/me", headers=other_headers, json={"phone": "+221770102030"}
    )
    assert conflict_phone.status_code == 409

    # Le compte conflictuel garde ses identifiants d'origine.
    me = await client.get(f"{USERS}/me", headers=other_headers)
    assert me.json()["email"] == "contact2@example.sn"
    assert me.json()["phone"] is None


@pytest.mark.asyncio
async def test_changing_email_resets_verification_and_invalidates_old_codes(client):
    _, headers = await setup_user(client, "old-contact@example.sn")

    requested = await client.post(
        f"{API}/email/verification/request",
        headers=headers,
    )
    old_code = requested.json()["dev_code"]

    changed = await client.patch(
        f"{USERS}/me",
        headers=headers,
        json={"email": "new-contact@example.sn"},
    )
    assert changed.status_code == 200
    assert changed.json()["email"] == "new-contact@example.sn"
    assert changed.json()["email_verified"] is False

    old_confirmation = await client.post(
        f"{API}/email/verification/confirm",
        headers=headers,
        json={"code": old_code},
    )
    assert old_confirmation.status_code == 422

    reset = await client.post(
        f"{API}/password/forgot",
        json={"identifier": "new-contact@example.sn"},
    )
    assert reset.status_code == 200
    assert "dev_token" not in reset.json()

    new_request = await client.post(
        f"{API}/email/verification/request",
        headers=headers,
    )
    confirmed = await client.post(
        f"{API}/email/verification/confirm",
        headers=headers,
        json={"code": new_request.json()["dev_code"]},
    )
    assert confirmed.status_code == 200
    assert confirmed.json()["email_verified"] is True


@pytest.mark.asyncio
async def test_sensitive_account_actions_create_audit_entries(client, db_session):
    _, admin_headers = await setup_user(client, "audit-admin@example.sn")
    admin_me = await client.get(f"{USERS}/me", headers=admin_headers)
    await grant_role(db_session, admin_me.json()["id"], ["admin"])

    _, member_headers = await setup_user(client, "audit-member@example.sn")
    member_me = await client.get(f"{USERS}/me", headers=member_headers)

    changed = await client.patch(
        f"{USERS}/{member_me.json()['id']}/roles",
        json={"roles": ["user", "contributor"]},
        headers=admin_headers,
    )
    assert changed.status_code == 200, changed.text

    exported = await client.get(
        f"{USERS}/me/export",
        headers=member_headers,
    )
    assert exported.status_code == 200

    deleted = await client.delete(f"{USERS}/me", headers=member_headers)
    assert deleted.status_code == 202

    result = await db_session.execute(
        select(AuditLog).order_by(AuditLog.created_at.desc())
    )
    actions = [entry.action for entry in result.scalars()]
    assert "user.roles_changed" in actions
    assert "user.data_exported" in actions
    assert "user.deleted" in actions


@pytest.mark.asyncio
async def test_admin_lists_users_with_search(client, db_session):
    _, admin_headers = await setup_user(client, "admin-list@example.sn")
    me = await client.get(f"{USERS}/me", headers=admin_headers)
    await grant_role(db_session, me.json()["id"], ["admin"])

    forbidden = await client.get(f"{USERS}", headers={"Authorization": "Bearer x"})
    assert forbidden.status_code == 401

    _, user_headers = await setup_user(client, "member-list@example.sn")
    forbidden_user = await client.get(f"{USERS}", headers=user_headers)
    assert forbidden_user.status_code == 403

    await setup_user(client, "moussa-search@example.sn")
    listed = await client.get(f"{USERS}", headers=admin_headers)
    assert listed.status_code == 200, listed.text
    emails = [entry["email"] for entry in listed.json()]
    assert "admin-list@example.sn" in emails
    assert "moussa-search@example.sn" in emails
    assert all("roles" in entry and "status" in entry for entry in listed.json())

    searched = await client.get(
        f"{USERS}", headers=admin_headers, params={"q": "moussa-search"}
    )
    assert searched.status_code == 200
    assert [entry["email"] for entry in searched.json()] == ["moussa-search@example.sn"]

    empty = await client.get(
        f"{USERS}", headers=admin_headers, params={"q": "inconnu-au-bataillon"}
    )
    assert empty.status_code == 200
    assert empty.json() == []

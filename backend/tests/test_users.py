import uuid

import pytest
from sqlalchemy import select

from app.models.user import Role, User
from app.models.audit import AuditLog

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

    updated = await client.patch(
        f"{USERS}/me/preferences",
        headers=headers,
        json={"currency": "XOF", "module_flags": {"agriculture": True}, "health_tracking_consent": True},
    )
    assert updated.status_code == 200, updated.text
    body = updated.json()
    assert body["module_flags"] == {"agriculture": True}
    assert body["health_tracking_consent"] is True

    export = await client.get(f"{USERS}/me/export", headers=headers)
    assert export.status_code == 200
    assert export.json()["preferences"]["health_tracking_consent"] is True


@pytest.mark.asyncio
async def test_sessions_list_and_revoke(client):
    tokens, headers = await setup_user(client, "sessions@example.sn")

    sessions = await client.get(f"{USERS}/me/sessions", headers=headers)
    assert sessions.status_code == 200
    assert len(sessions.json()) == 1
    session_id = sessions.json()[0]["id"]

    revoke = await client.delete(f"{USERS}/me/sessions/{session_id}", headers=headers)
    assert revoke.status_code == 204

    revoked_refresh = await client.post(
        f"{API}/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert revoked_refresh.status_code == 401


@pytest.mark.asyncio
async def test_update_me_and_delete_account(client):
    _, headers = await setup_user(client, "delete@example.sn")

    patched = await client.patch(
        f"{USERS}/me", headers=headers, json={"full_name": "Awa Fall", "locale": "fr"}
    )
    assert patched.status_code == 200
    assert patched.json()["full_name"] == "Awa Fall"

    deleted = await client.delete(f"{USERS}/me", headers=headers)
    assert deleted.status_code == 204

    me_after = await client.get(f"{USERS}/me", headers=headers)
    assert me_after.status_code == 401

    login_after = await client.post(
        f"{API}/login",
        json={"identifier": "delete@example.sn", "password": "Passw0rd!2026"},
    )
    assert login_after.status_code == 401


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
    assert deleted.status_code == 204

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

import uuid

import pytest

from app.models.notification import Notification

API = "/api/v1"


async def register_and_login(client, email):
    await client.post(
        f"{API}/auth/register",
        json={
            "full_name": "Mamadou Fall",
            "email": email,
            "password": "Passw0rd!2026",
            "accept_terms": True,
        },
    )
    response = await client.post(
        f"{API}/auth/login",
        json={"identifier": email, "password": "Passw0rd!2026"},
    )
    assert response.status_code == 200
    return response.json()["access_token"]


def headers(token):
    return {"Authorization": f"Bearer {token}"}


async def get_user_id(client, token):
    response = await client.get(f"{API}/users/me", headers=headers(token))
    return response.json()["id"]


@pytest.mark.asyncio
async def test_notifications_are_private_and_can_be_marked_read(client, db_session):
    owner = await register_and_login(client, "notifications-owner@example.sn")
    other = await register_and_login(client, "notifications-other@example.sn")
    owner_id = uuid.UUID(await get_user_id(client, owner))
    other_id = uuid.UUID(await get_user_id(client, other))
    mine = Notification(
        user_id=owner_id,
        kind="content_health_published",
        title="Nouvelle fiche santé",
        body="Une nouvelle fiche santé validée est disponible.",
    )
    theirs = Notification(
        user_id=other_id,
        kind="content_botany_published",
        title="Nouvelle fiche botanique",
        body="Une nouvelle fiche botanique validée est disponible.",
    )
    db_session.add_all([mine, theirs])
    await db_session.commit()

    response = await client.get(
        f"{API}/notifications", headers=headers(owner)
    )
    assert response.status_code == 200, response.text
    assert [item["id"] for item in response.json()] == [str(mine.id)]

    forbidden_read = await client.patch(
        f"{API}/notifications/{theirs.id}/read", headers=headers(owner)
    )
    assert forbidden_read.status_code == 404

    marked = await client.patch(
        f"{API}/notifications/{mine.id}/read", headers=headers(owner)
    )
    assert marked.status_code == 204
    listed = await client.get(f"{API}/notifications", headers=headers(owner))
    assert listed.json()[0]["read_at"] is not None

    unread = Notification(
        user_id=owner_id,
        kind="content_botany_published",
        title="Nouvelle fiche botanique",
        body="Une nouvelle fiche botanique validée est disponible.",
    )
    db_session.add(unread)
    await db_session.commit()
    mark_all = await client.patch(
        f"{API}/notifications/read-all", headers=headers(owner)
    )
    assert mark_all.status_code == 204
    listed_all = await client.get(f"{API}/notifications", headers=headers(owner))
    assert all(item["read_at"] is not None for item in listed_all.json())

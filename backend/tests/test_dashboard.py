from datetime import date
import uuid

import pytest
from sqlalchemy import select

from app.models.health import PersonalHealthNote
from app.models.user import UserPreference

API = "/api/v1"


async def register_and_login(client, email):
    await client.post(
        f"{API}/auth/register",
        json={
            "full_name": "Awa Diop",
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
async def test_dashboard_aggregates_are_authenticated_and_user_scoped(client):
    owner = await register_and_login(client, "dashboard-owner@example.sn")
    other = await register_and_login(client, "dashboard-other@example.sn")
    owner_farm = await client.post(
        f"{API}/agriculture/farms",
        json={"name": "Ferme privée"},
        headers=headers(owner),
    )
    other_farm = await client.post(
        f"{API}/agriculture/farms",
        json={"name": "Autre ferme"},
        headers=headers(other),
    )
    assert owner_farm.status_code == 201
    assert other_farm.status_code == 201

    unauthorized = await client.get(f"{API}/dashboard/summary")
    assert unauthorized.status_code == 401

    openapi = await client.get("/api/openapi.json")
    assert openapi.status_code == 200
    paths = openapi.json()["paths"]
    assert f"{API}/dashboard/summary" in paths
    assert f"{API}/notifications" in paths
    assert f"{API}/notifications/read-all" in paths

    response = await client.get(f"{API}/dashboard/summary", headers=headers(owner))
    assert response.status_code == 200, response.text
    summary = response.json()
    assert summary["farms"] == 1
    assert summary["farms_this_month"] == 1
    assert summary["consultations"] == 0
    assert summary["activities"][0]["kind"] == "farm_added"
    assert "Ferme privée" not in response.text
    assert "Autre ferme" not in response.text


@pytest.mark.asyncio
async def test_dashboard_health_metrics_obey_consent_and_hide_note_content(
    client, db_session
):
    token = await register_and_login(client, "dashboard-health@example.sn")
    user_id = uuid.UUID(await get_user_id(client, token))
    preference = await db_session.scalar(
        select(UserPreference).where(UserPreference.user_id == user_id)
    )
    assert preference is not None
    preference.health_tracking_consent = True
    db_session.add(
        PersonalHealthNote(
            user_id=user_id,
            recorded_at=date.today(),
            title="Titre médical privé",
            body="Détail médical confidentiel",
        )
    )
    await db_session.commit()

    consented = await client.get(
        f"{API}/dashboard/summary", headers=headers(token)
    )
    assert consented.status_code == 200, consented.text
    summary = consented.json()
    assert summary["consultations"] == 1
    assert summary["consultations_this_month"] == 1
    assert [activity["kind"] for activity in summary["activities"]] == [
        "health_note"
    ]
    assert "Titre médical privé" not in consented.text
    assert "Détail médical confidentiel" not in consented.text

    preference.health_tracking_consent = False
    await db_session.commit()
    withdrawn = await client.get(
        f"{API}/dashboard/summary", headers=headers(token)
    )
    assert withdrawn.status_code == 200, withdrawn.text
    assert withdrawn.json()["consultations"] == 0
    assert withdrawn.json()["activities"] == []

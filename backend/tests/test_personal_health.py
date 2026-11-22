import pytest

API = "/api/v1"


async def register_and_login(client, email, password="Passw0rd!2026", **overrides):
    payload = {
        "full_name": "Fatou Ndiaye",
        "email": email,
        "password": password,
        "accept_terms": True,
    }
    payload.update(overrides)
    await client.post(f"{API}/auth/register", json=payload)
    resp = await client.post(f"{API}/auth/login", json={"identifier": email, "password": password})
    return resp.json()["access_token"]


def header(token: str) -> dict:
    return {"Authorization": f"Bearer {token}"}


async def grant_health_consent(client, token: str) -> None:
    resp = await client.patch(
        f"{API}/users/me/preferences",
        json={"health_tracking_consent": True},
        headers=header(token),
    )
    assert resp.status_code == 200, resp.text
    assert resp.json()["health_tracking_consent"] is True


@pytest.mark.asyncio
async def test_personal_endpoints_forbidden_without_consent(client):
    token = await register_and_login(client, "ph-noconsent@example.sn")

    notes = await client.get(f"{API}/health/personal/notes", headers=header(token))
    assert notes.status_code == 403
    assert notes.json()["code"] == "FORBIDDEN"

    create_note = await client.post(
        f"{API}/health/personal/notes",
        json={"recorded_at": "2026-11-20", "body": "Ma note"},
        headers=header(token),
    )
    assert create_note.status_code == 403

    create_measure = await client.post(
        f"{API}/health/personal/measurements",
        json={"measured_at": "2026-11-20", "metric": "poids", "value": 75.0, "unit": "kg"},
        headers=header(token),
    )
    assert create_measure.status_code == 403


@pytest.mark.asyncio
async def test_notes_crud_after_consent(client):
    token = await register_and_login(client, "ph-notes@example.sn")
    await grant_health_consent(client, token)

    create = await client.post(
        f"{API}/health/personal/notes",
        json={"recorded_at": "2026-11-20", "title": "Consultation", "body": "Tension contrôlée chez le médecin."},
        headers=header(token),
    )
    assert create.status_code == 201, create.text
    note = create.json()
    assert note["title"] == "Consultation"
    assert note["recorded_at"] == "2026-11-20"

    listing = await client.get(f"{API}/health/personal/notes", headers=header(token))
    assert [n["id"] for n in listing.json()] == [note["id"]]

    update = await client.patch(
        f"{API}/health/personal/notes/{note['id']}",
        json={"body": "Tension normale, contrôle dans 3 mois."},
        headers=header(token),
    )
    assert update.status_code == 200
    assert update.json()["body"] == "Tension normale, contrôle dans 3 mois."
    assert update.json()["title"] == "Consultation"

    delete = await client.delete(f"{API}/health/personal/notes/{note['id']}", headers=header(token))
    assert delete.status_code == 204

    empty = await client.get(f"{API}/health/personal/notes", headers=header(token))
    assert empty.json() == []


@pytest.mark.asyncio
async def test_notes_are_private_to_their_owner(client):
    owner = await register_and_login(client, "ph-owner@example.sn")
    intruder = await register_and_login(client, "ph-intruder@example.sn")
    await grant_health_consent(client, owner)
    await grant_health_consent(client, intruder)

    create = await client.post(
        f"{API}/health/personal/notes",
        json={"recorded_at": "2026-11-21", "body": "Note privée"},
        headers=header(owner),
    )
    note_id = create.json()["id"]

    read = await client.get(f"{API}/health/personal/notes", headers=header(intruder))
    assert read.json() == []

    patch = await client.patch(
        f"{API}/health/personal/notes/{note_id}",
        json={"body": "Tentative d'intrusion"},
        headers=header(intruder),
    )
    assert patch.status_code == 404

    delete = await client.delete(f"{API}/health/personal/notes/{note_id}", headers=header(intruder))
    assert delete.status_code == 404


@pytest.mark.asyncio
async def test_measurements_crud_and_metric_validation(client):
    token = await register_and_login(client, "ph-measures@example.sn")
    await grant_health_consent(client, token)

    bad_metric = await client.post(
        f"{API}/health/personal/measurements",
        json={"measured_at": "2026-11-20", "metric": "taux_hemoglobine", "value": 12.0, "unit": "g/dL"},
        headers=header(token),
    )
    assert bad_metric.status_code == 422
    assert bad_metric.json()["code"] == "VALIDATION"

    create = await client.post(
        f"{API}/health/personal/measurements",
        json={"measured_at": "2026-11-20", "metric": "poids", "value": 75.5, "unit": "kg"},
        headers=header(token),
    )
    assert create.status_code == 201, create.text
    measurement = create.json()
    assert measurement["metric"] == "poids"
    assert measurement["value"] == 75.5
    assert measurement["unit"] == "kg"

    second = await client.post(
        f"{API}/health/personal/measurements",
        json={"measured_at": "2026-11-15", "metric": "tension_systolique", "value": 118.0, "unit": "mmHg"},
        headers=header(token),
    )
    assert second.status_code == 201

    listing = await client.get(f"{API}/health/personal/measurements", headers=header(token))
    # Tri décroissant par date de mesure
    assert [m["metric"] for m in listing.json()] == ["poids", "tension_systolique"]

    delete = await client.delete(
        f"{API}/health/personal/measurements/{measurement['id']}", headers=header(token)
    )
    assert delete.status_code == 204

    remaining = await client.get(f"{API}/health/personal/measurements", headers=header(token))
    assert [m["metric"] for m in remaining.json()] == ["tension_systolique"]


@pytest.mark.asyncio
async def test_consent_revocation_reblocks_access(client):
    token = await register_and_login(client, "ph-revoke@example.sn")
    await grant_health_consent(client, token)

    create = await client.post(
        f"{API}/health/personal/measurements",
        json={"measured_at": "2026-11-20", "metric": "temperature", "value": 37.2, "unit": "°C"},
        headers=header(token),
    )
    assert create.status_code == 201

    revoke = await client.patch(
        f"{API}/users/me/preferences",
        json={"health_tracking_consent": False},
        headers=header(token),
    )
    assert revoke.status_code == 200
    assert revoke.json()["health_tracking_consent"] is False

    blocked = await client.get(f"{API}/health/personal/measurements", headers=header(token))
    assert blocked.status_code == 403

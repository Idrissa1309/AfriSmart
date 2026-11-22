import pytest

AUTH = "/api/v1/auth"
API = "/api/v1/agriculture"


async def _register_and_login(client, email: str) -> str:
    response = await client.post(
        f"{AUTH}/register",
        json={
            "full_name": "Agriculteur Test",
            "email": email,
            "password": "Passw0rd!2026",
            "accept_terms": True,
        },
    )
    assert response.status_code == 201, response.text
    login = await client.post(
        f"{AUTH}/login", json={"identifier": email, "password": "Passw0rd!2026"}
    )
    assert login.status_code == 200, login.text
    return login.json()["access_token"]


def _h(token: str) -> dict:
    return {"Authorization": f"Bearer {token}"}


async def _create_farm(client, token: str, name="Ferme de Ndiaye", **overrides) -> dict:
    payload = {"name": name, "region": "Thiès", "locality": "Mbour", "total_area_ha": 5.0}
    payload.update(overrides)
    response = await client.post(f"{API}/farms", json=payload, headers=_h(token))
    assert response.status_code == 201, response.text
    return response.json()


@pytest.mark.asyncio
async def test_farm_crud_and_ownership_isolation(client):
    token_a = await _register_and_login(client, "a.farm@example.sn")
    token_b = await _register_and_login(client, "b.farm@example.sn")

    farm = await _create_farm(client, token_a)
    farm_id = farm["id"]

    listing = await client.get(f"{API}/farms", headers=_h(token_a))
    assert [f["id"] for f in listing.json()] == [farm_id]

    other = await client.get(f"{API}/farms", headers=_h(token_b))
    assert other.json() == []

    for method, path in (
        ("get", f"{API}/farms/{farm_id}"),
        ("get", f"{API}/farms/{farm_id}/detail"),
        ("delete", f"{API}/farms/{farm_id}"),
    ):
        resp = await getattr(client, method)(path, headers=_h(token_b))
        assert resp.status_code == 404, (method, path, resp.text)

    resp = await client.patch(
        f"{API}/farms/{farm_id}", json={"name": "Vol"}, headers=_h(token_b)
    )
    assert resp.status_code == 404

    resp = await client.post(
        f"{API}/farms/{farm_id}/parcels",
        json={"name": "Parcelle intrusive"},
        headers=_h(token_b),
    )
    assert resp.status_code == 404

    update = await client.patch(
        f"{API}/farms/{farm_id}", json={"name": "Ferme renommée"}, headers=_h(token_a)
    )
    assert update.status_code == 200 and update.json()["name"] == "Ferme renommée"

    deleted = await client.delete(f"{API}/farms/{farm_id}", headers=_h(token_a))
    assert deleted.status_code == 204
    listing_after = await client.get(f"{API}/farms", headers=_h(token_a))
    assert listing_after.json() == []


@pytest.mark.asyncio
async def test_full_flow_and_indicators(client):
    token = await _register_and_login(client, "flow@example.sn")
    farm = await _create_farm(client, token)
    farm_id = farm["id"]

    parcel = (
        await client.post(
            f"{API}/farms/{farm_id}/parcels",
            json={"name": "Parcelle Nord", "area_ha": 2.0, "soil_type": "sandy-clay"},
            headers=_h(token),
        )
    ).json()
    campaign = (
        await client.post(
            f"{API}/farms/{farm_id}/campaigns",
            json={"name": "Hivernage 2026", "season": "hivernage", "start_date": "2026-06-15"},
            headers=_h(token),
        )
    ).json()
    planting = (
        await client.post(
            f"{API}/campaigns/{campaign['id']}/plantings",
            json={
                "crop_name": "Riz",
                "parcel_id": parcel["id"],
                "variety": "Sahel 108",
                "area_ha": 2.0,
                "sowing_date": "2026-07-01",
            },
            headers=_h(token),
        )
    ).json()
    activity = (
        await client.post(
            f"{API}/plantings/{planting['id']}/activities",
            json={"type": "irrigation", "date": "2026-07-20", "description": "Arrosage matinal"},
            headers=_h(token),
        )
    ).json()
    assert activity["type"] == "irrigation"

    await client.post(
        f"{API}/farms/{farm_id}/expenses",
        json={"category": "intrants", "amount": 50000, "date": "2026-06-20", "campaign_id": campaign["id"]},
        headers=_h(token),
    )
    await client.post(
        f"{API}/farms/{farm_id}/expenses",
        json={"category": "main_oeuvre", "amount": 25000, "date": "2026-07-05"},
        headers=_h(token),
    )
    await client.post(
        f"{API}/farms/{farm_id}/revenues",
        json={"source": "vente_recolte", "amount": 120000, "date": "2026-10-10", "campaign_id": campaign["id"]},
        headers=_h(token),
    )
    await client.post(
        f"{API}/plantings/{planting['id']}/harvests",
        json={"date": "2026-10-05", "quantity": 500, "unit": "kg", "destination": "vente"},
        headers=_h(token),
    )
    await client.post(
        f"{API}/plantings/{planting['id']}/harvests",
        json={"date": "2026-10-06", "quantity": 2, "unit": "tonne", "destination": "stock"},
        headers=_h(token),
    )

    detail = await client.get(f"{API}/farms/{farm_id}/detail", headers=_h(token))
    assert detail.status_code == 200, detail.text
    data = detail.json()
    assert data["farm"]["id"] == farm_id
    assert len(data["parcels"]) == 1
    assert len(data["campaigns"]) == 1
    assert data["campaigns"][0]["plantings"][0]["crop_name"] == "Riz"
    assert len(data["campaigns"][0]["plantings"][0]["activities"]) == 1
    assert len(data["campaigns"][0]["plantings"][0]["harvests"]) == 2
    assert len(data["expenses"]) == 2
    assert len(data["revenues"]) == 1

    summary = data["summary"]
    assert summary["total_expenses"] == 75000.0
    assert summary["total_revenues"] == 120000.0
    assert summary["gross_result"] == 45000.0
    assert summary["cultivated_area_ha"] == 2.0
    assert summary["cost_per_ha"] == 37500.0
    assert summary["harvest_kg"] == 2500.0
    assert summary["yield_kg_per_ha"] == 1250.0


@pytest.mark.asyncio
async def test_summary_zero_expense_with_known_area(client):
    token = await _register_and_login(client, "zero@example.sn")
    farm = await _create_farm(client, token)
    campaign = (
        await client.post(
            f"{API}/farms/{farm['id']}/campaigns",
            json={"name": "Contre-saison 2026"},
            headers=_h(token),
        )
    ).json()
    await client.post(
        f"{API}/campaigns/{campaign['id']}/plantings",
        json={"crop_name": "Mil", "area_ha": 1.0},
        headers=_h(token),
    )

    summary = (
        await client.get(f"{API}/farms/{farm['id']}/summary", headers=_h(token))
    ).json()
    assert summary["total_expenses"] == 0.0
    assert summary["total_revenues"] == 0.0
    assert summary["gross_result"] == 0.0
    assert summary["cultivated_area_ha"] == 1.0
    assert summary["cost_per_ha"] == 0.0
    assert summary["harvest_kg"] == 0.0
    assert summary["yield_kg_per_ha"] is None


@pytest.mark.asyncio
async def test_summary_unknown_surface_returns_none(client):
    token = await _register_and_login(client, "nosurface@example.sn")
    farm = await _create_farm(client, token, total_area_ha=None)
    await client.post(
        f"{API}/farms/{farm['id']}/expenses",
        json={"category": "transport", "amount": 15000, "date": "2026-05-01"},
        headers=_h(token),
    )

    summary = (
        await client.get(f"{API}/farms/{farm['id']}/summary", headers=_h(token))
    ).json()
    assert summary["total_expenses"] == 15000.0
    assert summary["cultivated_area_ha"] is None
    assert summary["cost_per_ha"] is None
    assert summary["yield_kg_per_ha"] is None


@pytest.mark.asyncio
async def test_summary_incompatible_units_excluded(client):
    token = await _register_and_login(client, "units@example.sn")
    farm = await _create_farm(client, token)
    campaign = (
        await client.post(
            f"{API}/farms/{farm['id']}/campaigns",
            json={"name": "Hivernage unités"},
            headers=_h(token),
        )
    ).json()
    planting = (
        await client.post(
            f"{API}/campaigns/{campaign['id']}/plantings",
            json={"crop_name": "Arachide", "area_ha": 1.5},
            headers=_h(token),
        )
    ).json()
    await client.post(
        f"{API}/plantings/{planting['id']}/harvests",
        json={"date": "2026-11-01", "quantity": 10, "unit": "sac", "destination": "vente"},
        headers=_h(token),
    )

    summary = (
        await client.get(f"{API}/farms/{farm['id']}/summary", headers=_h(token))
    ).json()
    assert summary["harvest_kg"] == 0.0
    assert summary["yield_kg_per_ha"] is None


@pytest.mark.asyncio
async def test_harvest_destination_is_required(client):
    token = await _register_and_login(client, "dest@example.sn")
    farm = await _create_farm(client, token)
    campaign = (
        await client.post(
            f"{API}/farms/{farm['id']}/campaigns",
            json={"name": "Campagne destination"},
            headers=_h(token),
        )
    ).json()
    planting = (
        await client.post(
            f"{API}/campaigns/{campaign['id']}/plantings",
            json={"crop_name": "Tomate"},
            headers=_h(token),
        )
    ).json()

    missing = await client.post(
        f"{API}/plantings/{planting['id']}/harvests",
        json={"date": "2026-11-02", "quantity": 5, "unit": "kg"},
        headers=_h(token),
    )
    assert missing.status_code == 422

    invalid = await client.post(
        f"{API}/plantings/{planting['id']}/harvests",
        json={"date": "2026-11-02", "quantity": 5, "unit": "kg", "destination": "inconnue"},
        headers=_h(token),
    )
    assert invalid.status_code == 422


@pytest.mark.asyncio
async def test_activity_type_is_validated(client):
    token = await _register_and_login(client, "acttype@example.sn")
    farm = await _create_farm(client, token)
    campaign = (
        await client.post(
            f"{API}/farms/{farm['id']}/campaigns",
            json={"name": "Campagne activités"},
            headers=_h(token),
        )
    ).json()
    planting = (
        await client.post(
            f"{API}/campaigns/{campaign['id']}/plantings",
            json={"crop_name": "Oignon"},
            headers=_h(token),
        )
    ).json()

    resp = await client.post(
        f"{API}/plantings/{planting['id']}/activities",
        json={"type": "plage", "date": "2026-07-01"},
        headers=_h(token),
    )
    assert resp.status_code == 422


@pytest.mark.asyncio
async def test_cross_farm_references_rejected(client):
    token = await _register_and_login(client, "cross@example.sn")
    farm1 = await _create_farm(client, token, name="Ferme 1")
    farm2 = await _create_farm(client, token, name="Ferme 2")

    campaign = (
        await client.post(
            f"{API}/farms/{farm1['id']}/campaigns",
            json={"name": "Campagne ferme 1"},
            headers=_h(token),
        )
    ).json()

    resp = await client.post(
        f"{API}/farms/{farm2['id']}/expenses",
        json={"category": "autre", "amount": 1000, "date": "2026-05-05", "campaign_id": campaign["id"]},
        headers=_h(token),
    )
    assert resp.status_code == 404

    parcel_farm2 = (
        await client.post(
            f"{API}/farms/{farm2['id']}/parcels",
            json={"name": "Parcelle ferme 2"},
            headers=_h(token),
        )
    ).json()
    resp = await client.post(
        f"{API}/campaigns/{campaign['id']}/plantings",
        json={"crop_name": "Riz", "parcel_id": parcel_farm2["id"]},
        headers=_h(token),
    )
    assert resp.status_code == 404


@pytest.mark.asyncio
async def test_overview_counts(client):
    token = await _register_and_login(client, "overview@example.sn")
    farm = await _create_farm(client, token)
    campaign = (
        await client.post(
            f"{API}/farms/{farm['id']}/campaigns",
            json={"name": "Hivernage overview"},
            headers=_h(token),
        )
    ).json()
    await client.post(
        f"{API}/farms/{farm['id']}/expenses",
        json={"category": "equipement", "amount": 100, "date": "2026-05-02"},
        headers=_h(token),
    )
    await client.post(
        f"{API}/farms/{farm['id']}/revenues",
        json={"source": "vente", "amount": 250, "date": "2026-05-03"},
        headers=_h(token),
    )

    overview = (await client.get(f"{API}/overview", headers=_h(token))).json()
    assert overview["farms"] == 1
    assert overview["active_campaigns"] == 1
    assert overview["total_expenses"] == 100.0
    assert overview["total_revenues"] == 250.0
    assert overview["gross_result"] == 150.0

    close = await client.patch(
        f"{API}/campaigns/{campaign['id']}", json={"status": "closed"}, headers=_h(token)
    )
    assert close.status_code == 200 and close.json()["status"] == "closed"
    overview_after = (await client.get(f"{API}/overview", headers=_h(token))).json()
    assert overview_after["active_campaigns"] == 0


@pytest.mark.asyncio
async def test_agriculture_requires_authentication(client):
    resp = await client.get(f"{API}/farms")
    assert resp.status_code == 401

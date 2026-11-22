import pytest

from app.domain_services.irrigation import SYSTEM_EFFICIENCY, estimate_irrigation

API = "/api/v1"


async def register_and_login(client, email, password="Passw0rd!2026", **overrides):
    payload = {
        "full_name": "Awa Fall",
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


def test_complete_estimate_chain():
    result = estimate_irrigation(kc=1.0, et0_mm=5.0, effective_rain_mm=0.0, area_ha=2.0, efficiency=0.5)
    assert result["etc_mm_per_day"] == 5.0
    assert result["net_need_mm"] == 5.0
    assert result["gross_need_mm"] == 10.0
    assert result["volume_m3"] == 200.0  # 10 mm × 10 × 2 ha
    assert result["missing_data"] == []
    assert len(result["hypotheses"]) == 4
    assert "ETc = Kc × ET0" in result["hypotheses"][0]
    assert result["units"]["etc"] == "mm/jour"
    assert result["units"]["volume"] == "m³"
    assert "Estimation indicative" in result["warning"]


def test_rain_exceeds_need_clamps_net_to_zero():
    result = estimate_irrigation(kc=1.0, et0_mm=3.0, effective_rain_mm=4.0, area_ha=1.0, efficiency=0.5)
    assert result["etc_mm_per_day"] == 3.0
    assert result["net_need_mm"] == 0.0
    assert result["gross_need_mm"] == 0.0
    assert result["volume_m3"] == 0.0


def test_missing_area_and_efficiency_listed_and_volume_undefined():
    result = estimate_irrigation(kc=0.8, et0_mm=5.0)
    assert result["etc_mm_per_day"] == 4.0
    assert result["net_need_mm"] == 4.0
    assert result["gross_need_mm"] is None
    assert result["volume_m3"] is None
    assert len(result["missing_data"]) == 2
    assert any("surface" in item for item in result["missing_data"])
    assert any("efficacité" in item for item in result["missing_data"])
    # Les hypothèses restent affichées même avec des données manquantes
    assert len(result["hypotheses"]) == 4


def test_system_efficiency_reference_values():
    assert SYSTEM_EFFICIENCY == {"goutte_a_goutte": 0.9, "aspersion": 0.75, "gravitaire": 0.5}


@pytest.mark.asyncio
async def test_estimate_endpoint_requires_auth(client):
    resp = await client.post(
        f"{API}/agriculture/irrigation/estimate",
        json={"kc": 1.0, "et0_mm": 5.0},
    )
    assert resp.status_code == 401


@pytest.mark.asyncio
async def test_estimate_endpoint_validates_inputs(client):
    token = await register_and_login(client, "irrig-user@example.sn")

    bad_kc = await client.post(
        f"{API}/agriculture/irrigation/estimate",
        json={"kc": 0, "et0_mm": 5.0},
        headers=header(token),
    )
    assert bad_kc.status_code == 422

    bad_et0 = await client.post(
        f"{API}/agriculture/irrigation/estimate",
        json={"kc": 1.0, "et0_mm": -2.0},
        headers=header(token),
    )
    assert bad_et0.status_code == 422

    bad_efficiency = await client.post(
        f"{API}/agriculture/irrigation/estimate",
        json={"kc": 1.0, "et0_mm": 5.0, "efficiency": 1.5},
        headers=header(token),
    )
    assert bad_efficiency.status_code == 422


@pytest.mark.asyncio
async def test_estimate_endpoint_returns_hypotheses_and_warning(client):
    token = await register_and_login(client, "irrig-ok@example.sn")
    resp = await client.post(
        f"{API}/agriculture/irrigation/estimate",
        json={"kc": 1.0, "et0_mm": 5.0, "effective_rain_mm": 1.0, "area_ha": 2.0, "efficiency": 0.5},
        headers=header(token),
    )
    assert resp.status_code == 200, resp.text
    body = resp.json()
    assert body["etc_mm_per_day"] == 5.0
    assert body["net_need_mm"] == 4.0
    assert body["gross_need_mm"] == 8.0
    assert body["volume_m3"] == 160.0
    assert len(body["hypotheses"]) == 4
    assert "Estimation indicative" in body["warning"]

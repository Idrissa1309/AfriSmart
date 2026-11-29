import pytest


@pytest.mark.asyncio
async def test_health_echoes_request_id(client):
    response = await client.get("/health", headers={"X-Request-Id": "recette-p3-123"})

    assert response.status_code == 200
    assert response.headers["X-Request-Id"] == "recette-p3-123"


@pytest.mark.asyncio
async def test_health_generates_request_id(client):
    response = await client.get("/health")

    assert response.status_code == 200
    assert response.headers["X-Request-Id"]

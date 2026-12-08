import uuid

import pytest
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy import select

from app.models.user import Role, User

API = "/api/v1"


async def register_and_login(client, email, password="Passw0rd!2026", **overrides):
    payload = {
        "full_name": "Moussa Diop",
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


async def user_id_of(client, token: str) -> str:
    me = await client.get(f"{API}/users/me", headers=header(token))
    return me.json()["id"]


async def grant_role(db_session, user_id: str, codes: list[str]) -> None:
    """Attribue des rôles directement en base (amorçage du premier admin)."""
    result = await db_session.execute(select(User).where(User.id == uuid.UUID(user_id)))
    user = result.scalar_one()
    result = await db_session.execute(select(Role).where(Role.code.in_(codes)))
    user.roles = result.scalars().all()
    await db_session.commit()


async def promote(client, admin_token, user_token, roles):
    user_id = await user_id_of(client, user_token)
    resp = await client.patch(
        f"{API}/users/{user_id}/roles",
        json={"roles": roles},
        headers=header(admin_token),
    )
    assert resp.status_code == 200, resp.text
    return resp.json()


DISEASE_PAYLOAD = {
    "title": "Paludisme simple",
    "category": "infectieuse",
    "summary": "Maladie parasitaire transmise par les moustiques anophèles, fréquente pendant la saison des pluies.",
    "symptoms": ["Fièvre élevée", "Frissons", "Courbatures"],
    "warning_signs": ["Convulsions", "Somnolence inhabituelle", "Refus de boire"],
    "prevention": ["Moustiquaire imprégnée", "Élimination des eaux stagnantes"],
}


@pytest.mark.asyncio
async def test_health_endpoint(client):
    resp = await client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"


@pytest.mark.asyncio
async def test_health_reports_dependency_failure(client, monkeypatch):
    async def fail_check():
        raise SQLAlchemyError("database unavailable")

    monkeypatch.setattr("app.main._check_dependencies", fail_check)

    response = await client.get("/health")

    assert response.status_code == 503
    assert response.json() == {"status": "unavailable"}


@pytest.mark.asyncio
async def test_liveness_does_not_depend_on_database_or_redis(client, monkeypatch):
    async def fail_check():
        raise SQLAlchemyError("database unavailable")

    monkeypatch.setattr("app.main._check_dependencies", fail_check)

    response = await client.get("/health/live")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


@pytest.mark.asyncio
async def test_categories_requires_auth(client):
    resp = await client.get(f"{API}/health/categories")
    assert resp.status_code == 401


@pytest.mark.asyncio
async def test_categories_lists_seven_clinical_groups(client):
    token = await register_and_login(client, "cat@example.sn")
    resp = await client.get(f"{API}/health/categories", headers=header(token))
    assert resp.status_code == 200
    codes = [c["code"] for c in resp.json()["categories"]]
    assert codes == [
        "respiratoire",
        "cardiovasculaire",
        "metabolique",
        "digestive",
        "infectieuse",
        "dermatologique",
        "chronique",
    ]


@pytest.mark.asyncio
async def test_roles_endpoint_forbids_non_admin(client):
    user = await register_and_login(client, "roles1@example.sn")
    other = await register_and_login(client, "roles2@example.sn")
    me = await client.get(f"{API}/users/me", headers=header(other))
    resp = await client.patch(
        f"{API}/users/{me.json()['id']}/roles",
        json={"roles": ["admin"]},
        headers=header(user),
    )
    assert resp.status_code == 403

    unknown_role = await client.patch(
        f"{API}/users/{me.json()['id']}/roles",
        json={"roles": ["superhero"]},
        headers=header(user),
    )
    assert unknown_role.status_code == 403


@pytest.mark.asyncio
async def test_editorial_workflow_blocks_publish_without_sources_and_review(client, db_session):
    user = await register_and_login(client, "simple@example.sn")
    admin = await register_and_login(client, "admin@example.sn")
    contributor = await register_and_login(client, "contrib@example.sn")
    expert = await register_and_login(client, "expert@example.sn")
    await grant_role(db_session, await user_id_of(client, admin), ["admin"])
    await promote(client, admin, contributor, ["user", "contributor"])
    await promote(client, admin, expert, ["user", "expert"])

    create = await client.post(
        f"{API}/health/admin/diseases",
        json=DISEASE_PAYLOAD,
        headers=header(contributor),
    )
    assert create.status_code == 201, create.text
    disease = create.json()
    assert disease["status"] == "brouillon"
    assert disease["slug"] == "paludisme-simple"

    # Un simple utilisateur ne peut pas créer de fiche
    forbidden = await client.post(
        f"{API}/health/admin/diseases",
        json=DISEASE_PAYLOAD,
        headers=header(user),
    )
    assert forbidden.status_code == 403

    # Un contributeur ne peut pas valider la révision
    validate_forbidden = await client.post(
        f"{API}/health/admin/diseases/{disease['id']}/transition",
        json={"action": "validate"},
        headers=header(contributor),
    )
    assert validate_forbidden.status_code == 403

    # Publication directe depuis brouillon : interdite
    wrong_transition = await client.post(
        f"{API}/health/admin/diseases/{disease['id']}/transition",
        json={"action": "publish"},
        headers=header(admin),
    )
    assert wrong_transition.status_code == 422

    submit = await client.post(
        f"{API}/health/admin/diseases/{disease['id']}/transition",
        json={"action": "submit"},
        headers=header(contributor),
    )
    assert submit.status_code == 200, submit.text
    assert submit.json()["status"] == "en_revision"

    validate = await client.post(
        f"{API}/health/admin/diseases/{disease['id']}/transition",
        json={"action": "validate"},
        headers=header(expert),
    )
    assert validate.status_code == 200, validate.text
    assert validate.json()["status"] == "valide"
    assert validate.json()["reviewed_at"]

    # Publication sans source ni date de révision : refusée
    publish_without_source = await client.post(
        f"{API}/health/admin/diseases/{disease['id']}/transition",
        json={"action": "publish"},
        headers=header(admin),
    )
    assert publish_without_source.status_code == 422
    assert publish_without_source.json()["code"] == "VALIDATION"

    source = await client.post(
        f"{API}/health/sources",
        json={"title": "OMS — Paludisme", "publisher": "OMS", "kind": "institution"},
        headers=header(contributor),
    )
    assert source.status_code == 201, source.text
    source_id = source.json()["id"]

    patch = await client.patch(
        f"{API}/health/admin/diseases/{disease['id']}",
        json={"source_ids": [source_id], "next_revision_date": "2027-01-15"},
        headers=header(contributor),
    )
    assert patch.status_code == 200, patch.text

    # Publication sans date de révision déjà testée ; maintenant complète :
    publish = await client.post(
        f"{API}/health/admin/diseases/{disease['id']}/transition",
        json={"action": "publish"},
        headers=header(admin),
    )
    assert publish.status_code == 200, publish.text
    published = publish.json()
    assert published["status"] == "publie"
    assert published["published_at"]

    inbox = await client.get(f"{API}/notifications", headers=header(user))
    assert inbox.status_code == 200
    assert len(inbox.json()) == 1
    assert inbox.json()[0]["kind"] == "content_health_published"
    assert inbox.json()[0]["title"] == "Nouvelle fiche santé"
    assert "paludisme" not in inbox.text.lower()

    # Un simple utilisateur voit la fiche publiée avec ses sources
    listing = await client.get(f"{API}/health/diseases", headers=header(user))
    assert listing.status_code == 200
    slugs = [d["slug"] for d in listing.json()]
    assert "paludisme-simple" in slugs

    detail = await client.get(f"{API}/health/diseases/paludisme-simple", headers=header(user))
    assert detail.status_code == 200
    body = detail.json()
    assert body["warning_signs"] == DISEASE_PAYLOAD["warning_signs"]
    assert [s["publisher"] for s in body["sources"]] == ["OMS"]
    assert body["next_revision_date"] == "2027-01-15"

    # Suspendre la retire de l'espace public
    suspend = await client.post(
        f"{API}/health/admin/diseases/{disease['id']}/transition",
        json={"action": "suspend"},
        headers=header(admin),
    )
    assert suspend.status_code == 200
    detail_hidden = await client.get(f"{API}/health/diseases/paludisme-simple", headers=header(user))
    assert detail_hidden.status_code == 404

    listing_empty = await client.get(f"{API}/health/diseases", headers=header(user))
    assert "paludisme-simple" not in [d["slug"] for d in listing_empty.json()]


@pytest.mark.asyncio
async def test_unpublished_disease_hidden_and_category_filter(client, db_session):
    user = await register_and_login(client, "reader@example.sn")
    admin = await register_and_login(client, "admin2@example.sn")
    contributor = await register_and_login(client, "contrib2@example.sn")
    await grant_role(db_session, await user_id_of(client, admin), ["admin"])
    await promote(client, admin, contributor, ["user", "contributor"])

    resp = await client.post(
        f"{API}/health/admin/diseases",
        json={**DISEASE_PAYLOAD, "category": "chronique", "title": "Hypertension artérielle"},
        headers=header(contributor),
    )
    assert resp.status_code == 201
    disease = resp.json()

    # Le slug existe mais reste inaccessible tant qu'il n'est pas publié
    detail = await client.get(f"{API}/health/diseases/hypertension-arterielle", headers=header(user))
    assert detail.status_code == 404

    source = await client.post(
        f"{API}/health/sources",
        json={"title": "Guide national HTA", "publisher": "Ministère de la Santé", "kind": "guide"},
        headers=header(contributor),
    )
    await client.patch(
        f"{API}/health/admin/diseases/{disease['id']}",
        json={"source_ids": [source.json()["id"]], "next_revision_date": "2027-06-01"},
        headers=header(contributor),
    )
    for action in ("submit", "validate", "publish"):
        token = header(contributor if action == "submit" else admin)
        transition = await client.post(
            f"{API}/health/admin/diseases/{disease['id']}/transition",
            json={"action": action},
            headers=token,
        )
        assert transition.status_code == 200, transition.text

    listing = await client.get(
        f"{API}/health/diseases?category=chronique", headers=header(user)
    )
    assert [d["slug"] for d in listing.json()] == ["hypertension-arterielle"]

    search = await client.get(f"{API}/health/diseases?q=hypertension", headers=header(user))
    assert [d["slug"] for d in search.json()] == ["hypertension-arterielle"]

    # Source inconnue du registre : refusée
    bad_source = await client.patch(
        f"{API}/health/admin/diseases/{disease['id']}",
        json={"source_ids": ["00000000-0000-0000-0000-000000000000"]},
        headers=header(contributor),
    )
    assert bad_source.status_code == 422


@pytest.mark.asyncio
async def test_health_editorial_patch_can_clear_optional_fields(client, db_session):
    admin = await register_and_login(client, "patchhealthadmin@example.sn")
    contributor = await register_and_login(client, "patchhealthcontrib@example.sn")
    await grant_role(db_session, await user_id_of(client, admin), ["admin"])
    await promote(client, admin, contributor, ["user", "contributor"])

    create = await client.post(
        f"{API}/health/admin/diseases",
        json={
            **DISEASE_PAYLOAD,
            "nutrition": "Conseil facultatif",
            "next_revision_date": "2027-06-01",
        },
        headers=header(contributor),
    )
    assert create.status_code == 201, create.text

    patch = await client.patch(
        f"{API}/health/admin/diseases/{create.json()['id']}",
        json={"nutrition": None, "next_revision_date": None},
        headers=header(contributor),
    )
    assert patch.status_code == 200, patch.text
    assert patch.json()["nutrition"] is None
    assert patch.json()["next_revision_date"] is None


@pytest.mark.asyncio
async def test_emergency_contacts_admin_crud(client, db_session):
    user = await register_and_login(client, "citizen@example.sn")
    admin = await register_and_login(client, "admin3@example.sn")
    await grant_role(db_session, await user_id_of(client, admin), ["admin"])

    forbidden = await client.post(
        f"{API}/health/admin/emergency-contacts",
        json={"name": "Sapeurs-pompiers", "phone": "18", "category": "pompier"},
        headers=header(user),
    )
    assert forbidden.status_code == 403

    create = await client.post(
        f"{API}/health/admin/emergency-contacts",
        json={
            "name": "SAMU National",
            "phone": "15 15",
            "category": "ambulance",
            "description": "Urgences médicales",
            "sort_order": 1,
        },
        headers=header(admin),
    )
    assert create.status_code == 201, create.text
    contact = create.json()

    listing = await client.get(f"{API}/health/emergency-contacts", headers=header(user))
    assert [c["name"] for c in listing.json()] == ["SAMU National"]

    update = await client.patch(
        f"{API}/health/admin/emergency-contacts/{contact['id']}",
        json={"is_active": False},
        headers=header(admin),
    )
    assert update.status_code == 200

    listing_hidden = await client.get(f"{API}/health/emergency-contacts", headers=header(user))
    assert listing_hidden.json() == []

    delete = await client.delete(
        f"{API}/health/admin/emergency-contacts/{contact['id']}",
        headers=header(admin),
    )
    assert delete.status_code == 204

import uuid

import pytest
from sqlalchemy import select

from app.models.user import Role, User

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


PLANT_PAYLOAD = {
    "scientific_name": "Moringa oleifera",
    "common_name": "Moringa",
    "family": "Moringaceae",
    "name_wolof": "Nébéday",
    "name_pulaar": "Gawlo",
    "category": "alimentaire",
    "region": "Thiès",
    "description": "Arbre dont les feuilles et les gousses sont consommées pour leur richesse en nutriments.",
    "habitat": "Zones tropicales sèches, sols bien drainés",
    "benefits": [
        {"label": "Feuilles riches en fer et vitamine A", "level": "alimentaire"},
        {"label": "Usage traditionnel contre la fatigue", "level": "traditionnelle"},
    ],
    "traditional_usages": [
        "Les feuilles séchées sont utilisées en tisane dans les foyers wolof."
    ],
    "preparations": [
        {
            "name": "Soupe de feuilles de moringa",
            "kind": "plat",
            "ingredients": ["Feuilles fraîches", "Oignon", "Huile"],
            "steps": ["Laver les feuilles", "Faire revenir l'oignon", "Cuire 10 minutes"],
        }
    ],
}


def full_plant_payload(**overrides):
    payload = dict(PLANT_PAYLOAD)
    payload.update(overrides)
    return payload


async def seed_contributor(client, db_session, email):
    """Crée un admin (amorçage direct en base) et un contributeur promu via l'API."""
    admin = await register_and_login(client, email.replace("@", "+admin@"))
    await grant_role(db_session, await user_id_of(client, admin), ["admin"])
    contributor = await register_and_login(client, email)
    await promote(client, admin, contributor, ["user", "contributor"])
    return admin, contributor


async def publish_plant(client, admin, contributor, payload=PLANT_PAYLOAD, add_precautions=True):
    """Crée une fiche plante et la fait suivre jusqu'à publication."""
    create = await client.post(
        f"{API}/botany/admin/plants", json=payload, headers=header(contributor)
    )
    assert create.status_code == 201, create.text
    plant = create.json()

    source = await client.post(
        f"{API}/health/sources",
        json={"title": "FTG — Moringa", "publisher": "FTG", "kind": "institution"},
        headers=header(contributor),
    )
    assert source.status_code == 201, source.text

    patch_body = {"source_ids": [source.json()["id"]], "next_revision_date": "2027-03-01"}
    if add_precautions and not payload.get("precautions"):
        patch_body["precautions"] = ["Ne pas consommer l'écorce en grande quantité"]
    patch = await client.patch(
        f"{API}/botany/admin/plants/{plant['id']}",
        json=patch_body,
        headers=header(contributor),
    )
    assert patch.status_code == 200, patch.text

    for action in ("submit", "validate", "publish"):
        token = contributor if action == "submit" else admin
        transition = await client.post(
            f"{API}/botany/admin/plants/{plant['id']}/transition",
            json={"action": action},
            headers=header(token),
        )
        assert transition.status_code == 200, transition.text
    return plant


@pytest.mark.asyncio
async def test_botany_categories_requires_auth(client):
    resp = await client.get(f"{API}/botany/categories")
    assert resp.status_code == 401


@pytest.mark.asyncio
async def test_botany_editorial_patch_can_clear_optional_fields(client, db_session):
    admin, contributor = await seed_contributor(
        client, db_session, "patchbotany@example.sn"
    )
    create = await client.post(
        f"{API}/botany/admin/plants",
        json={
            **PLANT_PAYLOAD,
            "next_revision_date": "2027-06-01",
        },
        headers=header(contributor),
    )
    assert create.status_code == 201, create.text

    patch = await client.patch(
        f"{API}/botany/admin/plants/{create.json()['id']}",
        json={
            "common_name": None,
            "family": None,
            "name_wolof": None,
            "name_pulaar": None,
            "region": None,
            "habitat": None,
            "next_revision_date": None,
        },
        headers=header(contributor),
    )
    assert patch.status_code == 200, patch.text
    assert patch.json()["common_name"] is None
    assert patch.json()["family"] is None
    assert patch.json()["name_wolof"] is None
    assert patch.json()["name_pulaar"] is None
    assert patch.json()["region"] is None
    assert patch.json()["habitat"] is None
    assert patch.json()["next_revision_date"] is None


@pytest.mark.asyncio
async def test_categories_lists_six_plant_groups(client):
    token = await register_and_login(client, "botcat@example.sn")
    resp = await client.get(f"{API}/botany/categories", headers=header(token))
    assert resp.status_code == 200
    codes = [c["code"] for c in resp.json()["categories"]]
    assert codes == [
        "alimentaire",
        "medicinale",
        "aromatique",
        "condimentaire",
        "ornementale",
        "autre",
    ]


@pytest.mark.asyncio
async def test_roles_gate_botany_admin(client, db_session):
    user = await register_and_login(client, "botreader@example.sn")
    admin, contributor = await seed_contributor(client, db_session, "botroles@example.sn")

    forbidden = await client.post(
        f"{API}/botany/admin/plants",
        json=PLANT_PAYLOAD,
        headers=header(user),
    )
    assert forbidden.status_code == 403

    # Un contributeur ne peut ni valider ni publier
    create = await client.post(
        f"{API}/botany/admin/plants",
        json=full_plant_payload(scientific_name="Ocimum basilicum"),
        headers=header(contributor),
    )
    assert create.status_code == 201, create.text
    plant = create.json()

    validate_forbidden = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
        json={"action": "validate"},
        headers=header(contributor),
    )
    assert validate_forbidden.status_code == 403

    publish_forbidden = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
        json={"action": "publish"},
        headers=header(contributor),
    )
    assert publish_forbidden.status_code == 403

    # Un contributeur peut soumettre la fiche à révision
    submit = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
        json={"action": "submit"},
        headers=header(contributor),
    )
    assert submit.status_code == 200, submit.text
    assert submit.json()["status"] == "en_revision"

    # Le contributeur accède au registre des sources partagé
    sources = await client.get(f"{API}/health/sources", headers=header(contributor))
    assert sources.status_code == 200


@pytest.mark.asyncio
async def test_invalid_benefit_level_rejected(client, db_session):
    admin, contributor = await seed_contributor(client, db_session, "botlevel@example.sn")

    bad_level = await client.post(
        f"{API}/botany/admin/plants",
        json=full_plant_payload(benefits=[{"label": "Effet miracle", "level": "guerison"}]),
        headers=header(contributor),
    )
    assert bad_level.status_code == 422
    assert bad_level.json()["code"] == "VALIDATION"

    unknown_category = await client.post(
        f"{API}/botany/admin/plants",
        json=full_plant_payload(category="magique"),
        headers=header(contributor),
    )
    assert unknown_category.status_code == 422


@pytest.mark.asyncio
async def test_editorial_workflow_and_publish_guards(client, db_session):
    user = await register_and_login(client, "botuser@example.sn")
    admin, contributor = await seed_contributor(client, db_session, "botflow@example.sn")

    create = await client.post(
        f"{API}/botany/admin/plants",
        json=full_plant_payload(
            scientific_name="Azadirachta indica",
            common_name="Neem",
            name_wolof="Ndim",
            name_pulaar="Buki",
        ),
        headers=header(contributor),
    )
    assert create.status_code == 201, create.text
    plant = create.json()
    assert plant["status"] == "brouillon"
    assert plant["slug"] == "azadirachta-indica"
    assert plant["safety_established"] is False

    # Publication directe depuis brouillon : interdite
    wrong = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
        json={"action": "publish"},
        headers=header(admin),
    )
    assert wrong.status_code == 422

    for action in ("submit", "validate"):
        token = contributor if action == "submit" else admin
        transition = await client.post(
            f"{API}/botany/admin/plants/{plant['id']}/transition",
            json={"action": action},
            headers=header(token),
        )
        assert transition.status_code == 200, transition.text

    # Publication sans source ni date de révision : refusée
    publish_without_source = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
        json={"action": "publish"},
        headers=header(admin),
    )
    assert publish_without_source.status_code == 422
    assert publish_without_source.json()["code"] == "VALIDATION"

    # La fiche contient des préparations mais aucune précaution : refusée
    source = await client.post(
        f"{API}/health/sources",
        json={"title": "CIRAD — Moringa", "publisher": "CIRAD", "kind": "institution"},
        headers=header(contributor),
    )
    patch = await client.patch(
        f"{API}/botany/admin/plants/{plant['id']}",
        json={"source_ids": [source.json()["id"]], "next_revision_date": "2027-03-01"},
        headers=header(contributor),
    )
    assert patch.status_code == 200, patch.text

    publish_without_precautions = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
        json={"action": "publish"},
        headers=header(admin),
    )
    assert publish_without_precautions.status_code == 422
    assert "précaution" in publish_without_precautions.json()["message"].lower()

    add_precautions = await client.patch(
        f"{API}/botany/admin/plants/{plant['id']}",
        json={"precautions": ["Ne pas consommer les racines"]},
        headers=header(contributor),
    )
    assert add_precautions.status_code == 200

    publish = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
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
    assert inbox.json()[0]["kind"] == "content_botany_published"
    assert inbox.json()[0]["title"] == "Nouvelle fiche botanique"
    assert "azadirachta" not in inbox.text.lower()

    # La fiche publique expose usages traditionnels séparés des bénéfices
    detail = await client.get(f"{API}/botany/plants/azadirachta-indica", headers=header(user))
    assert detail.status_code == 200
    body = detail.json()
    assert body["safety_established"] is False
    assert len(body["benefits"]) == 2
    assert {b["level"] for b in body["benefits"]} == {"alimentaire", "traditionnelle"}
    assert body["traditional_usages"] == PLANT_PAYLOAD["traditional_usages"]
    assert body["precautions"] == ["Ne pas consommer les racines"]
    assert body["preparations"][0]["name"] == "Soupe de feuilles de moringa"
    assert [s["publisher"] for s in body["sources"]] == ["CIRAD"]

    # Les régions publiées alimentent le filtre
    regions = await client.get(f"{API}/botany/regions", headers=header(user))
    assert regions.status_code == 200
    assert "Thiès" in regions.json()["regions"]

    # Retrait de la publication
    suspend = await client.post(
        f"{API}/botany/admin/plants/{plant['id']}/transition",
        json={"action": "suspend"},
        headers=header(admin),
    )
    assert suspend.status_code == 200
    hidden = await client.get(f"{API}/botany/plants/azadirachta-indica", headers=header(user))
    assert hidden.status_code == 404


@pytest.mark.asyncio
async def test_published_plants_filters_and_search(client, db_session):
    user = await register_and_login(client, "botfilter@example.sn")
    admin, contributor = await seed_contributor(client, db_session, "botseed@example.sn")

    await publish_plant(client, admin, contributor)
    baobab = full_plant_payload(
        scientific_name="Adansonia digitata",
        common_name="Baobab",
        name_wolof="Gui",
        name_pulaar="Oda",
        category="alimentaire",
        region="Fatick",
        description="Fruit du baobab consommé en jus et feuilles utilisées en cuisine.",
        preparations=[],
        precautions=["Sécher les graines avant consommation"],
    )
    await publish_plant(client, admin, contributor, payload=baobab)

    # Une fiche en brouillon n'apparaît jamais
    draft = await client.post(
        f"{API}/botany/admin/plants",
        json=full_plant_payload(scientific_name="Hibiscus sabdariffa", preparations=[]),
        headers=header(contributor),
    )
    assert draft.status_code == 201

    listing = await client.get(f"{API}/botany/plants", headers=header(user))
    slugs = [p["slug"] for p in listing.json()]
    assert slugs == ["adansonia-digitata", "moringa-oleifera"]  # tri par nom scientifique

    by_category = await client.get(
        f"{API}/botany/plants?category=alimentaire", headers=header(user)
    )
    assert [p["slug"] for p in by_category.json()] == slugs

    by_region = await client.get(f"{API}/botany/plants?region=Fatick", headers=header(user))
    assert [p["slug"] for p in by_region.json()] == ["adansonia-digitata"]

    by_name = await client.get(f"{API}/botany/plants?q=moringa", headers=header(user))
    assert [p["slug"] for p in by_name.json()] == ["moringa-oleifera"]

    by_wolof = await client.get(f"{API}/botany/plants?q=gui", headers=header(user))
    assert [p["slug"] for p in by_wolof.json()] == ["adansonia-digitata"]

    empty = await client.get(f"{API}/botany/plants?q=inexistant", headers=header(user))
    assert empty.json() == []


@pytest.mark.asyncio
async def test_duplicate_scientific_name_slug_conflict(client, db_session):
    admin, contributor = await seed_contributor(client, db_session, "botslug@example.sn")

    payload = full_plant_payload(
        scientific_name="Vernonia amygdalina",
        common_name="Ndoung",
        preparations=[],
    )
    first = await client.post(
        f"{API}/botany/admin/plants", json=payload, headers=header(contributor)
    )
    assert first.status_code == 201

    duplicate = await client.post(
        f"{API}/botany/admin/plants", json=payload, headers=header(contributor)
    )
    assert duplicate.status_code == 409
    assert duplicate.json()["code"] == "CONFLICT"

import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import not_found_error
from app.models.agriculture import Campaign, Farm, KG_CONVERTIBLE_UNITS, Parcel, Planting
from app.models.user import User


async def get_owned_farm(session: AsyncSession, user: User, farm_id: uuid.UUID) -> Farm:
    farm = await session.get(Farm, farm_id)
    if farm is None or farm.owner_id != user.id or farm.deleted_at is not None:
        raise not_found_error("Exploitation introuvable")
    return farm


async def get_owned_parcel(session: AsyncSession, user: User, parcel_id: uuid.UUID) -> Parcel:
    parcel = await session.get(Parcel, parcel_id)
    if parcel is None or parcel.deleted_at is not None:
        raise not_found_error("Parcelle introuvable")
    await get_owned_farm(session, user, parcel.farm_id)
    return parcel


async def get_owned_campaign(session: AsyncSession, user: User, campaign_id: uuid.UUID) -> Campaign:
    campaign = await session.get(Campaign, campaign_id)
    if campaign is None or campaign.deleted_at is not None:
        raise not_found_error("Campagne introuvable")
    await get_owned_farm(session, user, campaign.farm_id)
    return campaign


async def get_owned_planting(session: AsyncSession, user: User, planting_id: uuid.UUID) -> Planting:
    planting = await session.get(Planting, planting_id)
    if planting is None:
        raise not_found_error("Culture introuvable")
    await get_owned_campaign(session, user, planting.campaign_id)
    return planting


def _visible_campaigns(farm: Farm, campaign_id: uuid.UUID | None) -> list[Campaign]:
    return [
        c
        for c in farm.campaigns
        if c.deleted_at is None and (campaign_id is None or c.id == campaign_id)
    ]


def compute_farm_summary(farm: Farm, campaign_id: uuid.UUID | None = None) -> dict:
    """Indicateurs par exploitation (et campagne optionnelle).

    Cas limites gérés :
    - zéro dépense → total 0 et coût/ha 0 si la surface cultivée est connue ;
    - surface inconnue → coût/ha et rendement à None ;
    - unités incompatibles (sac, pièce, poids variable) → exclues du calcul kg/rendement.
    """
    expenses = [
        e for e in farm.expenses if campaign_id is None or e.campaign_id == campaign_id
    ]
    revenues = [
        r for r in farm.revenues if campaign_id is None or r.campaign_id == campaign_id
    ]
    total_expenses = sum(float(e.amount) for e in expenses)
    total_revenues = sum(float(r.amount) for r in revenues)

    plantings = [p for c in _visible_campaigns(farm, campaign_id) for p in c.plantings]
    cultivated_area = sum(float(p.area_ha) for p in plantings if p.area_ha is not None)
    cost_per_ha = (
        round(total_expenses / cultivated_area, 2)
        if cultivated_area > 0
        else None
    )

    harvest_kg = 0.0
    for planting in plantings:
        for harvest in planting.harvests:
            factor = KG_CONVERTIBLE_UNITS.get(harvest.unit)
            if factor is not None:
                harvest_kg += float(harvest.quantity) * factor

    yield_kg_per_ha = (
        round(harvest_kg / cultivated_area, 3) if cultivated_area > 0 and harvest_kg > 0 else None
    )

    return {
        "farm_id": str(farm.id),
        "campaign_id": str(campaign_id) if campaign_id else None,
        "total_expenses": round(total_expenses, 2),
        "total_revenues": round(total_revenues, 2),
        "gross_result": round(total_revenues - total_expenses, 2),
        "cultivated_area_ha": round(cultivated_area, 2) if cultivated_area > 0 else None,
        "cost_per_ha": cost_per_ha,
        "harvest_kg": round(harvest_kg, 3),
        "yield_kg_per_ha": yield_kg_per_ha,
    }


async def compute_overview(session: AsyncSession, user_id: uuid.UUID) -> dict:
    from sqlalchemy import func

    from app.models.agriculture import Expense, Revenue

    farms_result = await session.execute(
        select(func.count(Farm.id)).where(
            Farm.owner_id == user_id, Farm.deleted_at.is_(None)
        )
    )
    farms = farms_result.scalar_one()

    campaigns_result = await session.execute(
        select(func.count(Campaign.id))
        .select_from(Campaign)
        .join(Farm, Campaign.farm_id == Farm.id)
        .where(
            Farm.owner_id == user_id,
            Farm.deleted_at.is_(None),
            Campaign.deleted_at.is_(None),
            Campaign.status == "active",
        )
    )
    active_campaigns = campaigns_result.scalar_one()

    expenses_result = await session.execute(
        select(func.coalesce(func.sum(Expense.amount), 0.0))
        .select_from(Expense)
        .join(Farm, Expense.farm_id == Farm.id)
        .where(Farm.owner_id == user_id, Farm.deleted_at.is_(None))
    )
    total_expenses = float(expenses_result.scalar_one())

    revenues_result = await session.execute(
        select(func.coalesce(func.sum(Revenue.amount), 0.0))
        .select_from(Revenue)
        .join(Farm, Revenue.farm_id == Farm.id)
        .where(Farm.owner_id == user_id, Farm.deleted_at.is_(None))
    )
    total_revenues = float(revenues_result.scalar_one())

    return {
        "farms": farms,
        "active_campaigns": active_campaigns,
        "total_expenses": round(total_expenses, 2),
        "total_revenues": round(total_revenues, 2),
        "gross_result": round(total_revenues - total_expenses, 2),
    }

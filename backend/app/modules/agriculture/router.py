import uuid
from datetime import date, datetime, timezone

from fastapi import APIRouter, Query, Response
from sqlalchemy import select

from app.core.deps import CurrentUser, SessionDep
from app.models.agriculture import (
    Activity,
    Campaign,
    Expense,
    Farm,
    Harvest,
    Parcel,
    Planting,
    Revenue,
)
from app.core.errors import not_found_error
from app.domain_services.irrigation import estimate_irrigation

from .schemas import (
    ActivityIn,
    ActivityOut,
    CampaignDetailOut,
    CampaignIn,
    CampaignOut,
    CampaignUpdateIn,
    ExpenseIn,
    ExpenseOut,
    FarmDetailOut,
    FarmIn,
    FarmOut,
    FarmSummaryOut,
    FarmUpdateIn,
    HarvestIn,
    HarvestOut,
    IrrigationEstimateIn,
    IrrigationEstimateOut,
    OverviewOut,
    ParcelIn,
    ParcelOut,
    PlantingIn,
    PlantingOut,
    PlantingDetailOut,
    RevenueIn,
    RevenueOut,
)
from .service import (
    compute_farm_summary,
    compute_overview,
    get_owned_campaign,
    get_owned_farm,
    get_owned_parcel,
    get_owned_planting,
)

router = APIRouter(prefix="/agriculture", tags=["agriculture"])


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _parse_uuid(value: str, label: str) -> uuid.UUID:
    try:
        return uuid.UUID(value)
    except ValueError:
        raise not_found_error(f"{label} introuvable")


def _visible_campaigns(farm: Farm) -> list[Campaign]:
    return sorted(
        (c for c in farm.campaigns if c.deleted_at is None),
        key=lambda c: c.created_at,
        reverse=True,
    )


# ---------------------------------------------------------------------------
# Exploitations
# ---------------------------------------------------------------------------


@router.post("/farms", status_code=201, response_model=FarmOut)
async def create_farm(data: FarmIn, user: CurrentUser, session: SessionDep) -> FarmOut:
    farm = Farm(
        owner_id=user.id,
        name=data.name.strip(),
        description=data.description,
        region=data.region,
        department=data.department,
        locality=data.locality,
        total_area_ha=data.total_area_ha,
    )
    session.add(farm)
    await session.commit()
    await session.refresh(farm)
    return FarmOut.from_farm(farm)


@router.get("/farms", response_model=list[FarmOut])
async def list_farms(user: CurrentUser, session: SessionDep) -> list[FarmOut]:
    result = await session.execute(
        select(Farm)
        .where(Farm.owner_id == user.id, Farm.deleted_at.is_(None))
        .order_by(Farm.created_at.desc())
    )
    return [FarmOut.from_farm(f) for f in result.scalars().all()]


@router.get("/overview", response_model=OverviewOut)
async def get_overview(user: CurrentUser, session: SessionDep) -> OverviewOut:
    return OverviewOut(**await compute_overview(session, user.id))


@router.get("/farms/{farm_id}", response_model=FarmOut)
async def get_farm(farm_id: uuid.UUID, user: CurrentUser, session: SessionDep) -> FarmOut:
    farm = await get_owned_farm(session, user, farm_id)
    return FarmOut.from_farm(farm)


@router.get("/farms/{farm_id}/detail", response_model=FarmDetailOut)
async def get_farm_detail(farm_id: uuid.UUID, user: CurrentUser, session: SessionDep) -> FarmDetailOut:
    farm = await get_owned_farm(session, user, farm_id)
    parcels = sorted(
        (p for p in farm.parcels if p.deleted_at is None),
        key=lambda p: p.created_at,
        reverse=True,
    )
    expenses = sorted(farm.expenses, key=lambda e: e.date, reverse=True)
    revenues = sorted(farm.revenues, key=lambda r: r.date, reverse=True)
    return FarmDetailOut(
        farm=FarmOut.from_farm(farm),
        summary=FarmSummaryOut(**compute_farm_summary(farm)),
        parcels=[ParcelOut.from_parcel(p) for p in parcels],
        campaigns=[CampaignDetailOut.from_campaign_detail(c) for c in _visible_campaigns(farm)],
        expenses=[ExpenseOut.from_expense(e) for e in expenses],
        revenues=[RevenueOut.from_revenue(r) for r in revenues],
    )


@router.get("/farms/{farm_id}/summary", response_model=FarmSummaryOut)
async def get_farm_summary(
    farm_id: uuid.UUID,
    user: CurrentUser,
    session: SessionDep,
    campaign_id: uuid.UUID | None = Query(default=None),
) -> FarmSummaryOut:
    farm = await get_owned_farm(session, user, farm_id)
    if campaign_id is not None:
        campaign = await get_owned_campaign(session, user, campaign_id)
        if campaign.farm_id != farm.id:
            raise not_found_error("Campagne introuvable")
    return FarmSummaryOut(**compute_farm_summary(farm, campaign_id))


@router.patch("/farms/{farm_id}", response_model=FarmOut)
async def update_farm(
    farm_id: uuid.UUID,
    data: FarmUpdateIn,
    user: CurrentUser,
    session: SessionDep,
) -> FarmOut:
    farm = await get_owned_farm(session, user, farm_id)
    if data.name is not None:
        farm.name = data.name.strip()
    if data.description is not None:
        farm.description = data.description
    if data.region is not None:
        farm.region = data.region
    if data.department is not None:
        farm.department = data.department
    if data.locality is not None:
        farm.locality = data.locality
    if data.total_area_ha is not None:
        farm.total_area_ha = data.total_area_ha
    await session.commit()
    await session.refresh(farm)
    return FarmOut.from_farm(farm)


@router.delete("/farms/{farm_id}", status_code=204)
async def delete_farm(farm_id: uuid.UUID, user: CurrentUser, session: SessionDep) -> Response:
    farm = await get_owned_farm(session, user, farm_id)
    farm.deleted_at = _now()
    await session.commit()
    return Response(status_code=204)


# ---------------------------------------------------------------------------
# Parcelles
# ---------------------------------------------------------------------------


@router.post("/farms/{farm_id}/parcels", status_code=201, response_model=ParcelOut)
async def create_parcel(
    farm_id: uuid.UUID,
    data: ParcelIn,
    user: CurrentUser,
    session: SessionDep,
) -> ParcelOut:
    farm = await get_owned_farm(session, user, farm_id)
    parcel = Parcel(
        farm_id=farm.id,
        name=data.name.strip(),
        area_ha=data.area_ha,
        soil_type=data.soil_type,
        location=data.location,
        notes=data.notes,
    )
    session.add(parcel)
    await session.commit()
    await session.refresh(parcel)
    return ParcelOut.from_parcel(parcel)


@router.get("/farms/{farm_id}/parcels", response_model=list[ParcelOut])
async def list_parcels(farm_id: uuid.UUID, user: CurrentUser, session: SessionDep) -> list[ParcelOut]:
    farm = await get_owned_farm(session, user, farm_id)
    parcels = sorted(
        (p for p in farm.parcels if p.deleted_at is None),
        key=lambda p: p.created_at,
        reverse=True,
    )
    return [ParcelOut.from_parcel(p) for p in parcels]


# ---------------------------------------------------------------------------
# Campagnes
# ---------------------------------------------------------------------------


@router.post("/farms/{farm_id}/campaigns", status_code=201, response_model=CampaignOut)
async def create_campaign(
    farm_id: uuid.UUID,
    data: CampaignIn,
    user: CurrentUser,
    session: SessionDep,
) -> CampaignOut:
    farm = await get_owned_farm(session, user, farm_id)
    campaign = Campaign(
        farm_id=farm.id,
        name=data.name.strip(),
        season=data.season,
        start_date=data.start_date,
        end_date=data.end_date,
        notes=data.notes,
    )
    session.add(campaign)
    await session.commit()
    await session.refresh(campaign)
    return CampaignOut.from_campaign(campaign)


@router.get("/farms/{farm_id}/campaigns", response_model=list[CampaignOut])
async def list_campaigns(farm_id: uuid.UUID, user: CurrentUser, session: SessionDep) -> list[CampaignOut]:
    farm = await get_owned_farm(session, user, farm_id)
    return [CampaignOut.from_campaign(c) for c in _visible_campaigns(farm)]


@router.patch("/campaigns/{campaign_id}", response_model=CampaignOut)
async def update_campaign(
    campaign_id: uuid.UUID,
    data: CampaignUpdateIn,
    user: CurrentUser,
    session: SessionDep,
) -> CampaignOut:
    campaign = await get_owned_campaign(session, user, campaign_id)
    if data.name is not None:
        campaign.name = data.name.strip()
    if data.season is not None:
        campaign.season = data.season
    if data.start_date is not None:
        campaign.start_date = data.start_date
    if data.end_date is not None:
        campaign.end_date = data.end_date
    if data.status is not None:
        campaign.status = data.status
    if data.notes is not None:
        campaign.notes = data.notes
    await session.commit()
    await session.refresh(campaign)
    return CampaignOut.from_campaign(campaign)


# ---------------------------------------------------------------------------
# Cultures / plantations
# ---------------------------------------------------------------------------


@router.post("/campaigns/{campaign_id}/plantings", status_code=201, response_model=PlantingOut)
async def create_planting(
    campaign_id: uuid.UUID,
    data: PlantingIn,
    user: CurrentUser,
    session: SessionDep,
) -> PlantingOut:
    campaign = await get_owned_campaign(session, user, campaign_id)
    parcel_id: uuid.UUID | None = None
    if data.parcel_id is not None:
        parcel = await get_owned_parcel(session, user, _parse_uuid(data.parcel_id, "Parcelle"))
        if parcel.farm_id != campaign.farm_id:
            raise not_found_error("Parcelle introuvable")
        parcel_id = parcel.id
    planting = Planting(
        campaign_id=campaign.id,
        parcel_id=parcel_id,
        crop_name=data.crop_name.strip(),
        variety=data.variety,
        area_ha=data.area_ha,
        sowing_date=data.sowing_date,
        expected_harvest_date=data.expected_harvest_date,
        notes=data.notes,
    )
    session.add(planting)
    await session.commit()
    await session.refresh(planting)
    return PlantingOut.from_planting(planting)


@router.get("/campaigns/{campaign_id}/plantings", response_model=list[PlantingOut])
async def list_plantings(
    campaign_id: uuid.UUID, user: CurrentUser, session: SessionDep
) -> list[PlantingOut]:
    campaign = await get_owned_campaign(session, user, campaign_id)
    plantings = sorted(campaign.plantings, key=lambda p: p.created_at, reverse=True)
    return [PlantingOut.from_planting(p) for p in plantings]


# ---------------------------------------------------------------------------
# Activités
# ---------------------------------------------------------------------------


@router.post("/plantings/{planting_id}/activities", status_code=201, response_model=ActivityOut)
async def create_activity(
    planting_id: uuid.UUID,
    data: ActivityIn,
    user: CurrentUser,
    session: SessionDep,
) -> ActivityOut:
    planting = await get_owned_planting(session, user, planting_id)
    activity = Activity(
        planting_id=planting.id,
        type=data.type,
        date=data.date,
        description=data.description,
    )
    session.add(activity)
    await session.commit()
    await session.refresh(activity)
    return ActivityOut.from_activity(activity)


@router.get("/plantings/{planting_id}/activities", response_model=list[ActivityOut])
async def list_activities(
    planting_id: uuid.UUID, user: CurrentUser, session: SessionDep
) -> list[ActivityOut]:
    planting = await get_owned_planting(session, user, planting_id)
    activities = sorted(planting.activities, key=lambda a: a.date, reverse=True)
    return [ActivityOut.from_activity(a) for a in activities]


# ---------------------------------------------------------------------------
# Récoltes
# ---------------------------------------------------------------------------


@router.post("/plantings/{planting_id}/harvests", status_code=201, response_model=HarvestOut)
async def create_harvest(
    planting_id: uuid.UUID,
    data: HarvestIn,
    user: CurrentUser,
    session: SessionDep,
) -> HarvestOut:
    planting = await get_owned_planting(session, user, planting_id)
    harvest = Harvest(
        planting_id=planting.id,
        date=data.date,
        quantity=data.quantity,
        unit=data.unit,
        destination=data.destination,
        destination_detail=data.destination_detail,
    )
    session.add(harvest)
    await session.commit()
    await session.refresh(harvest)
    return HarvestOut.from_harvest(harvest)


@router.get("/plantings/{planting_id}/harvests", response_model=list[HarvestOut])
async def list_harvests(
    planting_id: uuid.UUID, user: CurrentUser, session: SessionDep
) -> list[HarvestOut]:
    planting = await get_owned_planting(session, user, planting_id)
    harvests = sorted(planting.harvests, key=lambda h: h.date, reverse=True)
    return [HarvestOut.from_harvest(h) for h in harvests]


# ---------------------------------------------------------------------------
# Dépenses & recettes
# ---------------------------------------------------------------------------


async def _resolve_campaign_for_farm(
    session, user, farm: Farm, campaign_id: str | None
) -> uuid.UUID | None:
    if campaign_id is None:
        return None
    campaign = await get_owned_campaign(session, user, _parse_uuid(campaign_id, "Campagne"))
    if campaign.farm_id != farm.id:
        raise not_found_error("Campagne introuvable")
    return campaign.id


@router.post("/farms/{farm_id}/expenses", status_code=201, response_model=ExpenseOut)
async def create_expense(
    farm_id: uuid.UUID,
    data: ExpenseIn,
    user: CurrentUser,
    session: SessionDep,
) -> ExpenseOut:
    farm = await get_owned_farm(session, user, farm_id)
    campaign_id = await _resolve_campaign_for_farm(session, user, farm, data.campaign_id)
    expense = Expense(
        farm_id=farm.id,
        campaign_id=campaign_id,
        category=data.category,
        amount=data.amount,
        date=data.date,
        description=data.description,
    )
    session.add(expense)
    await session.commit()
    await session.refresh(expense)
    return ExpenseOut.from_expense(expense)


@router.get("/farms/{farm_id}/expenses", response_model=list[ExpenseOut])
async def list_expenses(
    farm_id: uuid.UUID,
    user: CurrentUser,
    session: SessionDep,
    campaign_id: uuid.UUID | None = Query(default=None),
) -> list[ExpenseOut]:
    farm = await get_owned_farm(session, user, farm_id)
    expenses = sorted(
        (
            e
            for e in farm.expenses
            if campaign_id is None or e.campaign_id == campaign_id
        ),
        key=lambda e: e.date,
        reverse=True,
    )
    return [ExpenseOut.from_expense(e) for e in expenses]


@router.post("/farms/{farm_id}/revenues", status_code=201, response_model=RevenueOut)
async def create_revenue(
    farm_id: uuid.UUID,
    data: RevenueIn,
    user: CurrentUser,
    session: SessionDep,
) -> RevenueOut:
    farm = await get_owned_farm(session, user, farm_id)
    campaign_id = await _resolve_campaign_for_farm(session, user, farm, data.campaign_id)
    revenue = Revenue(
        farm_id=farm.id,
        campaign_id=campaign_id,
        source=data.source,
        amount=data.amount,
        date=data.date,
        description=data.description,
    )
    session.add(revenue)
    await session.commit()
    await session.refresh(revenue)
    return RevenueOut.from_revenue(revenue)


@router.get("/farms/{farm_id}/revenues", response_model=list[RevenueOut])
async def list_revenues(
    farm_id: uuid.UUID,
    user: CurrentUser,
    session: SessionDep,
    campaign_id: uuid.UUID | None = Query(default=None),
) -> list[RevenueOut]:
    farm = await get_owned_farm(session, user, farm_id)
    revenues = sorted(
        (
            r
            for r in farm.revenues
            if campaign_id is None or r.campaign_id == campaign_id
        ),
        key=lambda r: r.date,
        reverse=True,
    )
    return [RevenueOut.from_revenue(r) for r in revenues]


@router.post("/irrigation/estimate", response_model=IrrigationEstimateOut)
async def estimate_irrigation_endpoint(
    data: IrrigationEstimateIn, _: CurrentUser
) -> IrrigationEstimateOut:
    return IrrigationEstimateOut.from_estimate(
        estimate_irrigation(
            kc=data.kc,
            et0_mm=data.et0_mm,
            effective_rain_mm=data.effective_rain_mm,
            area_ha=data.area_ha,
            efficiency=data.efficiency,
        )
    )

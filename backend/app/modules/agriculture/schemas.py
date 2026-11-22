from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, Field

ExpenseCategory = Literal["intrants", "main_oeuvre", "equipement", "transport", "autre"]
ActivityType = Literal["semis", "irrigation", "fertilisation", "traitement", "desherbage", "recolte", "autre"]
HarvestDestination = Literal["autoconsommation", "vente", "stock", "don", "transformation", "autre"]
HarvestUnit = Literal["kg", "tonne", "sac", "piece"]


class FarmIn(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    description: str | None = None
    region: str | None = None
    department: str | None = None
    locality: str | None = None
    total_area_ha: float | None = Field(default=None, gt=0)


class FarmUpdateIn(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    description: str | None = None
    region: str | None = None
    department: str | None = None
    locality: str | None = None
    total_area_ha: float | None = Field(default=None, gt=0)


class FarmOut(BaseModel):
    id: str
    name: str
    description: str | None
    region: str | None
    department: str | None
    locality: str | None
    total_area_ha: float | None
    currency: str
    created_at: datetime

    @classmethod
    def from_farm(cls, farm) -> "FarmOut":
        return cls(
            id=str(farm.id),
            name=farm.name,
            description=farm.description,
            region=farm.region,
            department=farm.department,
            locality=farm.locality,
            total_area_ha=float(farm.total_area_ha) if farm.total_area_ha is not None else None,
            currency=farm.currency,
            created_at=farm.created_at,
        )


class ParcelIn(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    area_ha: float | None = Field(default=None, gt=0)
    soil_type: str | None = None
    location: str | None = None
    notes: str | None = None


class ParcelOut(BaseModel):
    id: str
    farm_id: str
    name: str
    area_ha: float | None
    soil_type: str | None
    location: str | None
    notes: str | None

    @classmethod
    def from_parcel(cls, parcel) -> "ParcelOut":
        return cls(
            id=str(parcel.id),
            farm_id=str(parcel.farm_id),
            name=parcel.name,
            area_ha=float(parcel.area_ha) if parcel.area_ha is not None else None,
            soil_type=parcel.soil_type,
            location=parcel.location,
            notes=parcel.notes,
        )


class CampaignIn(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    season: str | None = None
    start_date: date | None = None
    end_date: date | None = None
    notes: str | None = None


class CampaignUpdateIn(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    season: str | None = None
    start_date: date | None = None
    end_date: date | None = None
    status: Literal["active", "closed"] | None = None
    notes: str | None = None


class CampaignOut(BaseModel):
    id: str
    farm_id: str
    name: str
    season: str | None
    start_date: date | None
    end_date: date | None
    status: str
    notes: str | None

    @classmethod
    def from_campaign(cls, campaign) -> "CampaignOut":
        return cls(
            id=str(campaign.id),
            farm_id=str(campaign.farm_id),
            name=campaign.name,
            season=campaign.season,
            start_date=campaign.start_date,
            end_date=campaign.end_date,
            status=campaign.status,
            notes=campaign.notes,
        )


class PlantingIn(BaseModel):
    crop_name: str = Field(min_length=1, max_length=120)
    parcel_id: str | None = None
    variety: str | None = None
    area_ha: float | None = Field(default=None, gt=0)
    sowing_date: date | None = None
    expected_harvest_date: date | None = None
    notes: str | None = None


class PlantingOut(BaseModel):
    id: str
    campaign_id: str
    parcel_id: str | None
    crop_name: str
    variety: str | None
    area_ha: float | None
    sowing_date: date | None
    expected_harvest_date: date | None
    status: str
    notes: str | None

    @classmethod
    def from_planting(cls, planting) -> "PlantingOut":
        return cls(
            id=str(planting.id),
            campaign_id=str(planting.campaign_id),
            parcel_id=str(planting.parcel_id) if planting.parcel_id else None,
            crop_name=planting.crop_name,
            variety=planting.variety,
            area_ha=float(planting.area_ha) if planting.area_ha is not None else None,
            sowing_date=planting.sowing_date,
            expected_harvest_date=planting.expected_harvest_date,
            status=planting.status,
            notes=planting.notes,
        )


class ActivityIn(BaseModel):
    type: ActivityType
    date: date
    description: str | None = None


class ActivityOut(BaseModel):
    id: str
    planting_id: str
    type: str
    date: date
    description: str | None

    @classmethod
    def from_activity(cls, activity) -> "ActivityOut":
        return cls(
            id=str(activity.id),
            planting_id=str(activity.planting_id),
            type=activity.type,
            date=activity.date,
            description=activity.description,
        )


class ExpenseIn(BaseModel):
    category: ExpenseCategory
    amount: float = Field(gt=0)
    date: date
    campaign_id: str | None = None
    description: str | None = None


class ExpenseOut(BaseModel):
    id: str
    farm_id: str
    campaign_id: str | None
    category: str
    amount: float
    date: date
    description: str | None

    @classmethod
    def from_expense(cls, expense) -> "ExpenseOut":
        return cls(
            id=str(expense.id),
            farm_id=str(expense.farm_id),
            campaign_id=str(expense.campaign_id) if expense.campaign_id else None,
            category=expense.category,
            amount=float(expense.amount),
            date=expense.date,
            description=expense.description,
        )


class RevenueIn(BaseModel):
    source: str | None = None
    amount: float = Field(gt=0)
    date: date
    campaign_id: str | None = None
    description: str | None = None


class RevenueOut(BaseModel):
    id: str
    farm_id: str
    campaign_id: str | None
    source: str | None
    amount: float
    date: date
    description: str | None

    @classmethod
    def from_revenue(cls, revenue) -> "RevenueOut":
        return cls(
            id=str(revenue.id),
            farm_id=str(revenue.farm_id),
            campaign_id=str(revenue.campaign_id) if revenue.campaign_id else None,
            source=revenue.source,
            amount=float(revenue.amount),
            date=revenue.date,
            description=revenue.description,
        )


class HarvestIn(BaseModel):
    date: date
    quantity: float = Field(gt=0)
    unit: HarvestUnit
    destination: HarvestDestination
    destination_detail: str | None = None


class HarvestOut(BaseModel):
    id: str
    planting_id: str
    date: date
    quantity: float
    unit: str
    destination: str
    destination_detail: str | None

    @classmethod
    def from_harvest(cls, harvest) -> "HarvestOut":
        return cls(
            id=str(harvest.id),
            planting_id=str(harvest.planting_id),
            date=harvest.date,
            quantity=float(harvest.quantity),
            unit=harvest.unit,
            destination=harvest.destination,
            destination_detail=harvest.destination_detail,
        )


class FarmSummaryOut(BaseModel):
    farm_id: str
    campaign_id: str | None
    total_expenses: float
    total_revenues: float
    gross_result: float
    cultivated_area_ha: float | None
    cost_per_ha: float | None
    harvest_kg: float
    yield_kg_per_ha: float | None


class PlantingDetailOut(PlantingOut):
    activities: list[ActivityOut]
    harvests: list[HarvestOut]

    @classmethod
    def from_planting_detail(cls, planting) -> "PlantingDetailOut":
        base = PlantingOut.from_planting(planting)
        return cls(
            **base.model_dump(),
            activities=sorted(
                (ActivityOut.from_activity(a) for a in planting.activities),
                key=lambda a: a.date,
                reverse=True,
            ),
            harvests=sorted(
                (HarvestOut.from_harvest(h) for h in planting.harvests),
                key=lambda h: h.date,
                reverse=True,
            ),
        )


class CampaignDetailOut(CampaignOut):
    plantings: list[PlantingDetailOut]

    @classmethod
    def from_campaign_detail(cls, campaign) -> "CampaignDetailOut":
        base = CampaignOut.from_campaign(campaign)
        ordered = sorted(campaign.plantings, key=lambda p: p.created_at, reverse=True)
        return cls(
            **base.model_dump(),
            plantings=[PlantingDetailOut.from_planting_detail(p) for p in ordered],
        )


class FarmDetailOut(BaseModel):
    farm: FarmOut
    summary: FarmSummaryOut
    parcels: list[ParcelOut]
    campaigns: list[CampaignDetailOut]
    expenses: list[ExpenseOut]
    revenues: list[RevenueOut]


class OverviewOut(BaseModel):
    farms: int
    active_campaigns: int
    total_expenses: float
    total_revenues: float
    gross_result: float


class IrrigationEstimateIn(BaseModel):
    kc: float = Field(gt=0, le=2)
    et0_mm: float = Field(ge=0)
    effective_rain_mm: float = Field(default=0, ge=0)
    area_ha: float | None = Field(default=None, gt=0)
    efficiency: float | None = Field(default=None, gt=0, le=1)


class IrrigationEstimateOut(BaseModel):
    etc_mm_per_day: float
    net_need_mm: float
    gross_need_mm: float | None
    volume_m3: float | None
    area_ha: float | None
    efficiency: float | None
    missing_data: list[str]
    hypotheses: list[str]
    units: dict
    warning: str

    @classmethod
    def from_estimate(cls, estimate: dict) -> "IrrigationEstimateOut":
        return cls(
            etc_mm_per_day=estimate["etc_mm_per_day"],
            net_need_mm=estimate["net_need_mm"],
            gross_need_mm=estimate["gross_need_mm"],
            volume_m3=estimate["volume_m3"],
            area_ha=estimate["area_ha"],
            efficiency=estimate["efficiency"],
            missing_data=estimate["missing_data"],
            hypotheses=estimate["hypotheses"],
            units=estimate["units"],
            warning=estimate["warning"],
        )

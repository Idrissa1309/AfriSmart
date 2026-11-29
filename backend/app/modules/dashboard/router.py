from datetime import datetime
from typing import Literal

from fastapi import APIRouter
from pydantic import BaseModel

from app.core.deps import CurrentUser, SessionDep
from app.models.user import User

from .service import get_dashboard_summary

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


class DashboardActivityOut(BaseModel):
    kind: Literal["farm_added", "health_note", "ai_question"]
    created_at: datetime


class DashboardSummaryOut(BaseModel):
    farms: int
    farms_this_month: int
    consultations: int
    consultations_this_month: int
    plants: int
    ai_conversations: int
    ai_conversations_this_month: int
    activities: list[DashboardActivityOut]


@router.get("/summary", response_model=DashboardSummaryOut)
async def dashboard_summary(user: CurrentUser, session: SessionDep) -> DashboardSummaryOut:
    return DashboardSummaryOut(**await get_dashboard_summary(session, user))

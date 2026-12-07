from typing import Annotated

from fastapi import APIRouter, Depends, Request, Response

from app.core.deps import CurrentUser, SessionDep
from app.core.security import hash_ip

from . import service
from .schemas import (
    ForgotPasswordIn,
    ForgotPasswordOut,
    EmailVerificationIn,
    EmailVerificationOut,
    GoogleLoginIn,
    LoginIn,
    RefreshIn,
    RegisterIn,
    ResetPasswordIn,
    TokenPairOut,
)
from ..users.schemas import UserOut

router = APIRouter(prefix="/auth", tags=["auth"])


def _request_context(request: Request) -> tuple[str | None, str | None, str | None]:
    ip = request.client.host if request.client else None
    device_info = request.headers.get("user-agent")
    request_id = getattr(request.state, "request_id", None)
    return ip, device_info, request_id


@router.post("/register", response_model=UserOut, status_code=201)
async def register(data: RegisterIn, session: SessionDep, request: Request) -> UserOut:
    ip, _, request_id = _request_context(request)
    user = await service.register(
        data,
        session,
        ip=ip,
        ip_hash=hash_ip(ip) if ip else None,
        request_id=request_id,
    )
    return UserOut.from_user(user)


@router.post("/login", response_model=TokenPairOut)
async def login(data: LoginIn, session: SessionDep, request: Request) -> TokenPairOut:
    ip, device_info, request_id = _request_context(request)
    return await service.login(data, session, ip=ip, device_info=device_info, request_id=request_id)


@router.post("/google", response_model=TokenPairOut)
async def google_login(
    data: GoogleLoginIn,
    session: SessionDep,
    request: Request,
) -> TokenPairOut:
    ip, device_info, request_id = _request_context(request)
    return await service.google_login(
        data,
        session,
        ip=ip,
        device_info=device_info,
        request_id=request_id,
    )


@router.post("/refresh", response_model=TokenPairOut)
async def refresh(data: RefreshIn, session: SessionDep) -> TokenPairOut:
    return await service.refresh(data, session)


@router.post("/logout", status_code=204)
async def logout(data: RefreshIn, session: SessionDep) -> Response:
    await service.logout(data, session)
    return Response(status_code=204)


@router.post(
    "/email/verification/request",
    response_model=EmailVerificationOut,
    response_model_exclude_none=True,
)
async def request_email_verification(
    user: CurrentUser,
    session: SessionDep,
    request: Request,
) -> EmailVerificationOut:
    ip, _, request_id = _request_context(request)
    return await service.request_email_verification(
        user,
        session,
        ip=ip,
        request_id=request_id,
    )


@router.post("/email/verification/confirm", response_model=UserOut)
async def confirm_email_verification(
    data: EmailVerificationIn,
    user: CurrentUser,
    session: SessionDep,
    request: Request,
) -> UserOut:
    ip, _, request_id = _request_context(request)
    verified_user = await service.confirm_email_verification(
        data,
        user,
        session,
        ip=ip,
        request_id=request_id,
    )
    return UserOut.from_user(verified_user)


@router.post(
    "/password/forgot",
    response_model=ForgotPasswordOut,
    response_model_exclude_none=True,
)
async def forgot_password(
    data: ForgotPasswordIn,
    session: SessionDep,
    request: Request,
) -> ForgotPasswordOut:
    ip, _, request_id = _request_context(request)
    return await service.forgot_password(
        data,
        session,
        ip=ip,
        request_id=request_id,
    )


@router.post("/password/reset", status_code=204)
async def reset_password(
    data: ResetPasswordIn,
    session: SessionDep,
    request: Request,
) -> Response:
    ip, _, _ = _request_context(request)
    await service.reset_password(data, session, ip=ip)
    return Response(status_code=204)

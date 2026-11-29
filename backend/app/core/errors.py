import logging
from typing import Any

from fastapi import Request
from fastapi.responses import JSONResponse

logger = logging.getLogger("afrismart.errors")


class AppError(Exception):
    def __init__(
        self,
        code: str,
        message: str,
        status_code: int = 400,
        details: list[dict[str, Any]] | None = None,
    ) -> None:
        self.code = code
        self.message = message
        self.status_code = status_code
        self.details = details or []
        super().__init__(message)


def validation_error(message: str, field: str | None = None) -> AppError:
    details: list[dict[str, Any]] = []
    if field:
        details.append({"field": field, "issue": message})
    return AppError("VALIDATION", message, 422, details)


def auth_error(message: str = "Authentification requise") -> AppError:
    return AppError("AUTH", message, 401)


def forbidden_error(message: str = "Accès refusé") -> AppError:
    return AppError("FORBIDDEN", message, 403)


def not_found_error(message: str = "Ressource introuvable") -> AppError:
    return AppError("NOT_FOUND", message, 404)


def conflict_error(message: str) -> AppError:
    return AppError("CONFLICT", message, 409)


def rate_limited_error(message: str = "Trop de tentatives, réessayez plus tard") -> AppError:
    return AppError("RATE_LIMITED", message, 429)


def _payload(request: Request, code: str, message: str, details: list[dict[str, Any]]) -> dict[str, Any]:
    return {
        "code": code,
        "message": message,
        "details": details,
        "request_id": getattr(request.state, "request_id", None),
    }


async def app_error_handler(request: Request, exc: AppError) -> JSONResponse:
    return JSONResponse(
        status_code=exc.status_code,
        content=_payload(request, exc.code, exc.message, exc.details),
    )


async def generic_error_handler(request: Request, exc: Exception) -> JSONResponse:
    logger.error(
        "unhandled_exception",
        extra={
            "request_id": getattr(request.state, "request_id", None),
            "http_method": request.method,
            "route": request.url.path,
            "status_code": 500,
            "error_type": type(exc).__name__,
        },
        exc_info=(type(exc), exc, exc.__traceback__),
    )
    return JSONResponse(
        status_code=500,
        content=_payload(request, "SERVER", "Une erreur interne est survenue", []),
    )

import asyncio
import logging
import time
import uuid
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from redis.exceptions import RedisError
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.ai.lifecycle import ensure_rag_corpus
from app.core.config import settings
from app.core.database import SessionLocal, engine
from app.core.errors import AppError, app_error_handler, generic_error_handler
from app.core.rate_limit import check_rate_limit_backend, close_rate_limit_client
from app.core.observability import configure_json_logging
from app.modules.agriculture.router import router as agriculture_router
from app.modules.ai.router import router as ai_router
from app.modules.auth.router import router as auth_router
from app.modules.botany.router import router as botany_router
from app.modules.dashboard.router import router as dashboard_router
from app.modules.health.router import router as health_router
from app.modules.notifications.router import router as notifications_router
from app.modules.users.deletion import purge_expired_account_deletions
from app.modules.users.router import router as users_router


@asynccontextmanager
async def lifespan(_: FastAPI):
    purge_task: asyncio.Task | None = None
    try:
        # Amorçage idempotent : n'indexe que si le corpus est vide (base neuve).
        await ensure_rag_corpus()
        purge_task = asyncio.create_task(_account_deletion_purge_loop())
        yield
    finally:
        if purge_task is not None:
            purge_task.cancel()
            try:
                await purge_task
            except asyncio.CancelledError:
                pass
        await close_rate_limit_client()


async def _account_deletion_purge_loop() -> None:
    while True:
        try:
            async with SessionLocal() as session:
                deleted_count = await purge_expired_account_deletions(session)
                await session.commit()
        except SQLAlchemyError as exc:
            logging.getLogger("afrismart.account_deletion").error(
                "expired_account_purge_failed",
                extra={"error_type": type(exc).__name__},
            )
        else:
            if deleted_count:
                logging.getLogger("afrismart.account_deletion").info(
                    "expired_accounts_purged",
                    extra={"count": deleted_count},
                )
        await asyncio.sleep(3600)


app = FastAPI(
    title="AfriSmart API",
    version="0.1.0",
    docs_url="/api/docs",
    openapi_url="/api/openapi.json",
    lifespan=lifespan,
)

configure_json_logging()

if settings.cors_origins == ["*"]:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_methods=["*"],
        allow_headers=["*"],
    )
else:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )


@app.middleware("http")
async def request_id_middleware(request: Request, call_next):
    started = time.perf_counter()
    request_id = request.headers.get("X-Request-Id") or str(uuid.uuid4())
    request.state.request_id = request_id
    response = await call_next(request)
    response.headers["X-Request-Id"] = request_id
    logging.getLogger("afrismart.http").info(
        "request_completed",
        extra={
            "request_id": request_id,
            "http_method": request.method,
            "route": request.url.path,
            "status_code": response.status_code,
            "duration_ms": round((time.perf_counter() - started) * 1000, 2),
        },
    )
    return response


app.add_exception_handler(AppError, app_error_handler)
app.add_exception_handler(Exception, generic_error_handler)

app.include_router(auth_router, prefix="/api/v1")
app.include_router(users_router, prefix="/api/v1")
app.include_router(agriculture_router, prefix="/api/v1")
app.include_router(dashboard_router, prefix="/api/v1")
app.include_router(health_router, prefix="/api/v1")
app.include_router(notifications_router, prefix="/api/v1")
app.include_router(botany_router, prefix="/api/v1")
app.include_router(ai_router, prefix="/api/v1")


async def _check_dependencies() -> None:
    async with engine.connect() as connection:
        await connection.execute(text("SELECT 1"))
    await check_rate_limit_backend()


@app.get("/health", response_model=None)
async def health(request: Request) -> dict | JSONResponse:
    try:
        await asyncio.wait_for(_check_dependencies(), timeout=3)
    except (SQLAlchemyError, RedisError, OSError, asyncio.TimeoutError) as exc:
        logging.getLogger("afrismart.health").warning(
            "dependency_health_check_failed",
            extra={
                "request_id": getattr(request.state, "request_id", None),
                "error_type": type(exc).__name__,
            },
        )
        return JSONResponse(
            status_code=503,
            content={"status": "unavailable"},
        )
    return {"status": "ok", "environment": settings.environment}


@app.get("/health/live")
async def liveness() -> dict:
    return {"status": "ok"}

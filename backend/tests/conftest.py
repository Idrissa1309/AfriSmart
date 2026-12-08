import os
import tempfile

# Environnement de test : SQLite + secret dédié, définis AVANT tout import app.
_tmp = tempfile.mkdtemp(prefix="afrismart-test-")
os.environ["AFRISMART_DATABASE_URL"] = f"sqlite+aiosqlite:///{_tmp}/test.db"
os.environ["AFRISMART_JWT_SECRET"] = "test-secret-key-for-tests-32-bytes"
os.environ["AFRISMART_ENVIRONMENT"] = "development"

from alembic import command  # noqa: E402
from alembic.config import Config  # noqa: E402
import pytest  # noqa: E402
from sqlalchemy import event  # noqa: E402

from app.core.database import engine, get_session  # noqa: E402
from app.main import app  # noqa: E402


@event.listens_for(engine.sync_engine, "connect")
def _disable_sqlite_driver_transaction_management(dbapi_connection, _):
    if engine.dialect.name == "sqlite":
        dbapi_connection.isolation_level = None
        dbapi_connection.execute("PRAGMA foreign_keys=ON")


@event.listens_for(engine.sync_engine, "begin")
def _start_sqlite_transaction(connection):
    if connection.dialect.name == "sqlite":
        connection.exec_driver_sql("BEGIN")


ALEMBIC_INI = os.path.join(os.path.dirname(__file__), "..", "alembic.ini")


@pytest.fixture(scope="session", autouse=True)
def _migrated_database():
    cfg = Config(ALEMBIC_INI)
    command.upgrade(cfg, "head")
    yield
    import asyncio

    asyncio.run(engine.dispose())


@pytest.fixture(autouse=True)
async def _db_transaction(_migrated_database):
    from sqlalchemy.ext.asyncio import AsyncSession
    from app.core.rate_limit import _hits

    _hits.clear()

    connection = await engine.connect()
    transaction = await connection.begin()

    async def override_session():
        async with AsyncSession(
            bind=connection,
            expire_on_commit=False,
            join_transaction_mode="create_savepoint",
        ) as session:
            yield session

    app.dependency_overrides[get_session] = override_session
    try:
        yield connection
    finally:
        app.dependency_overrides.pop(get_session, None)
        await transaction.rollback()
        await connection.close()


@pytest.fixture
async def client():
    from httpx import ASGITransport, AsyncClient

    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


@pytest.fixture
async def db_session(_db_transaction):
    from sqlalchemy.ext.asyncio import AsyncSession

    async with AsyncSession(
        bind=_db_transaction,
        expire_on_commit=False,
        join_transaction_mode="create_savepoint",
    ) as session:
        yield session

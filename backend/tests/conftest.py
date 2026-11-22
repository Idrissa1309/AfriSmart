import os
import tempfile

# Environnement de test : SQLite + secret dédié, définis AVANT tout import app.
_tmp = tempfile.mkdtemp(prefix="afrismart-test-")
os.environ["AFRISMART_DATABASE_URL"] = f"sqlite+aiosqlite:///{_tmp}/test.db"
os.environ["AFRISMART_JWT_SECRET"] = "test-secret-key"
os.environ["AFRISMART_ENVIRONMENT"] = "development"

from alembic import command  # noqa: E402
from alembic.config import Config  # noqa: E402
import pytest  # noqa: E402

from app.core.database import engine  # noqa: E402
from app.main import app  # noqa: E402

ALEMBIC_INI = os.path.join(os.path.dirname(__file__), "..", "alembic.ini")


@pytest.fixture(scope="session", autouse=True)
def _migrated_database():
    cfg = Config(ALEMBIC_INI)
    command.upgrade(cfg, "head")
    yield
    import asyncio

    asyncio.run(engine.dispose())


@pytest.fixture
async def client():
    from httpx import ASGITransport, AsyncClient

    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


@pytest.fixture
async def db_session():
    from sqlalchemy.ext.asyncio import AsyncSession

    async with AsyncSession(engine) as session:
        yield session

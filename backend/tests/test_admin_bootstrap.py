import pytest
from sqlalchemy import select

from app.core.admin_bootstrap import AdminBootstrapError, bootstrap_admin
from app.models.audit import AuditLog
from app.models.user import User


@pytest.mark.asyncio
async def test_bootstrap_creates_first_admin_and_audit_entry(db_session, monkeypatch):
    monkeypatch.setattr("app.core.admin_bootstrap.settings.admin_bootstrap_token", "one-time-secret")

    user = await bootstrap_admin(
        db_session,
        bootstrap_token="one-time-secret",
        full_name="Administratrice AfriSmart",
        email="bootstrap-admin@example.sn",
        password="Passw0rd!2026",
    )

    assert user.role_codes == ["admin"]
    audit = await db_session.execute(
        select(AuditLog).where(AuditLog.action == "admin.bootstrap")
    )
    assert audit.scalar_one().entity_id == str(user.id)

    with pytest.raises(AdminBootstrapError, match="existe déjà"):
        await bootstrap_admin(
            db_session,
            bootstrap_token="one-time-secret",
            full_name="Deuxième Admin",
            email="second-admin@example.sn",
            password="Passw0rd!2026",
        )


@pytest.mark.asyncio
async def test_bootstrap_rejects_invalid_token_without_creating_user(db_session, monkeypatch):
    monkeypatch.setattr("app.core.admin_bootstrap.settings.admin_bootstrap_token", "one-time-secret")

    with pytest.raises(AdminBootstrapError, match="invalide"):
        await bootstrap_admin(
            db_session,
            bootstrap_token="wrong-token",
            full_name="Administrateur Refusé",
            email="bootstrap-refuse@example.sn",
            password="Passw0rd!2026",
        )

    result = await db_session.execute(select(User).where(User.email == "bootstrap-refuse@example.sn"))
    assert result.scalar_one_or_none() is None

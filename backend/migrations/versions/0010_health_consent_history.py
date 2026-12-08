"""Keep a versioned history of health-tracking consent changes."""

import uuid
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "0010"
down_revision: Union[str, None] = "0009"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    consent_events = op.create_table(
        "health_consent_events",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column(
            "user_id",
            sa.Uuid(),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("action", sa.String(length=16), nullable=False),
        sa.Column("consent_version", sa.String(length=40), nullable=False),
        sa.Column(
            "recorded_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.CheckConstraint(
            "action IN ('granted', 'revoked')",
            name="ck_health_consent_events_action",
        ),
    )
    op.create_index(
        "ix_health_consent_events_user_recorded_at",
        "health_consent_events",
        ["user_id", "recorded_at"],
    )

    preferences = sa.table(
        "user_preferences",
        sa.column("user_id", sa.Uuid()),
        sa.column("health_tracking_consent", sa.Boolean()),
        sa.column("health_consent_at", sa.DateTime(timezone=True)),
    )
    existing_grants = (
        op.get_bind()
        .execute(
            sa.select(
                preferences.c.user_id,
                preferences.c.health_consent_at,
            ).where(
                preferences.c.health_tracking_consent.is_(True),
                preferences.c.health_consent_at.is_not(None),
            )
        )
        .all()
    )
    if existing_grants:
        op.get_bind().execute(
            consent_events.insert(),
            [
                {
                    "id": uuid.uuid4(),
                    "user_id": row.user_id,
                    "action": "granted",
                    "consent_version": "legacy-unversioned",
                    "recorded_at": row.health_consent_at,
                }
                for row in existing_grants
            ],
        )


def downgrade() -> None:
    op.drop_index(
        "ix_health_consent_events_user_recorded_at",
        table_name="health_consent_events",
    )
    op.drop_table("health_consent_events")

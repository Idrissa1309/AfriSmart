"""Phase 4 — module Botanique : fiches plantes vérifiées, bénéfices à 4
niveaux de preuve, usages traditionnels séparés, préparations, précautions"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision: str = "0004"
down_revision: Union[str, None] = "0003"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

JSON_LIST = sa.JSON().with_variant(postgresql.JSONB(), "postgresql")


def upgrade() -> None:
    op.create_table(
        "botanical_plants",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("slug", sa.String(180), nullable=False, unique=True, index=True),
        sa.Column("scientific_name", sa.String(160), nullable=False),
        sa.Column("common_name", sa.String(120)),
        sa.Column("family", sa.String(80)),
        sa.Column("name_wolof", sa.String(120)),
        sa.Column("name_pulaar", sa.String(120)),
        sa.Column("category", sa.String(40), nullable=False),
        sa.Column("region", sa.String(80)),
        sa.Column("description", sa.Text(), nullable=False),
        sa.Column("habitat", sa.Text()),
        sa.Column("benefits", JSON_LIST),
        sa.Column("traditional_usages", JSON_LIST),
        sa.Column("precautions", JSON_LIST),
        sa.Column("safety_established", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("preparations", JSON_LIST),
        sa.Column("source_ids", JSON_LIST),
        sa.Column("status", sa.String(20), nullable=False, server_default="brouillon", index=True),
        sa.Column("revision_note", sa.Text()),
        sa.Column("reviewed_at", sa.DateTime(timezone=True)),
        sa.Column("reviewed_by", sa.Uuid(), sa.ForeignKey("users.id", ondelete="SET NULL")),
        sa.Column("next_revision_date", sa.Date()),
        sa.Column("published_at", sa.DateTime(timezone=True)),
        sa.Column("created_by", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )


def downgrade() -> None:
    op.drop_table("botanical_plants")

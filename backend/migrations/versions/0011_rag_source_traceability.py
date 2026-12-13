"""Ajoute les références vérifiables aux sources des chunks RAG."""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision: str = "0011"
down_revision: Union[str, None] = "0010"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

JSON_LIST = sa.JSON().with_variant(postgresql.JSONB(), "postgresql")


def upgrade() -> None:
    op.add_column("rag_chunks", sa.Column("source_url", sa.String(500)))
    op.add_column("rag_chunks", sa.Column("source_ids", JSON_LIST))
    op.add_column(
        "rag_chunks",
        sa.Column("document_id", sa.Uuid()),
    )
    op.create_index("ix_rag_chunks_document_id", "rag_chunks", ["document_id"])


def downgrade() -> None:
    op.drop_index("ix_rag_chunks_document_id", table_name="rag_chunks")
    op.drop_column("rag_chunks", "document_id")
    op.drop_column("rag_chunks", "source_ids")
    op.drop_column("rag_chunks", "source_url")

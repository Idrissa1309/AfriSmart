"""Socle : comptes, rôles, sessions, préférences, audit

Note : les schémas PostgreSQL (core / agriculture / health) du modèle de données
cible seront ajoutés à l'arrivée des modules métier ; le socle utilise des
tables plates portables PostgreSQL / SQLite.
"""

import uuid
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision: str = "0001"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

ROLES = [
    ("user", "Utilisateur"),
    ("contributor", "Contributeur"),
    ("expert", "Expert / réviseur"),
    ("admin", "Administrateur"),
]

PERMISSIONS = [
    ("platform.use", "Utiliser la plateforme"),
    ("content.propose", "Proposer un contenu éditorial"),
    ("content.review", "Réviser un contenu éditorial"),
    ("content.publish", "Publier un contenu éditorial"),
    ("admin.users.manage", "Gérer les utilisateurs"),
]


def _uuid5(label: str) -> uuid.UUID:
    return uuid.uuid5(uuid.NAMESPACE_URL, f"afrismart:{label}")


def upgrade() -> None:
    op.create_table(
        "users",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("full_name", sa.String(120), nullable=False),
        sa.Column("email", sa.String(255), unique=True, index=True),
        sa.Column("phone", sa.String(20), unique=True, index=True),
        sa.Column("password_hash", sa.String(255), nullable=False),
        sa.Column("status", sa.String(20), nullable=False, server_default="active"),
        sa.Column("locale", sa.String(10), nullable=False, server_default="fr"),
        sa.Column("accepted_terms_at", sa.DateTime(timezone=True)),
        sa.Column("deleted_at", sa.DateTime(timezone=True)),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_table(
        "roles",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("code", sa.String(40), nullable=False, unique=True),
        sa.Column("name", sa.String(80), nullable=False),
    )
    op.create_table(
        "permissions",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("code", sa.String(80), nullable=False, unique=True),
        sa.Column("name", sa.String(120), nullable=False),
    )
    op.create_table(
        "role_permissions",
        sa.Column("role_id", sa.Uuid(), sa.ForeignKey("roles.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("permission_id", sa.Uuid(), sa.ForeignKey("permissions.id", ondelete="CASCADE"), primary_key=True),
    )
    op.create_table(
        "user_roles",
        sa.Column("user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("role_id", sa.Uuid(), sa.ForeignKey("roles.id", ondelete="CASCADE"), primary_key=True),
    )
    op.create_table(
        "user_preferences",
        sa.Column("user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("language", sa.String(10), nullable=False, server_default="fr"),
        sa.Column("currency", sa.String(3), nullable=False, server_default="XOF"),
        sa.Column("units_profile", sa.String(20), nullable=False, server_default="metric"),
        sa.Column("date_format", sa.String(20), nullable=False, server_default="dd/MM/yyyy"),
        sa.Column("module_flags", sa.JSON().with_variant(postgresql.JSONB(), "postgresql")),
        sa.Column("notification_prefs", sa.JSON().with_variant(postgresql.JSONB(), "postgresql")),
        sa.Column("health_tracking_consent", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("health_consent_at", sa.DateTime(timezone=True)),
    )
    op.create_table(
        "sessions",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True),
        sa.Column("refresh_token_hash", sa.String(128), nullable=False, unique=True),
        sa.Column("device_info", sa.String(255)),
        sa.Column("ip_hash", sa.String(64)),
        sa.Column("remember_me", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("revoked_at", sa.DateTime(timezone=True)),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_table(
        "password_reset_tokens",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True),
        sa.Column("token_hash", sa.String(128), nullable=False, unique=True),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("used_at", sa.DateTime(timezone=True)),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_table(
        "audit_logs",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("actor_user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="SET NULL"), index=True),
        sa.Column("action", sa.String(64), nullable=False, index=True),
        sa.Column("entity_type", sa.String(64)),
        sa.Column("entity_id", sa.String(64)),
        sa.Column("diff", sa.JSON().with_variant(postgresql.JSONB(), "postgresql")),
        sa.Column("ip_hash", sa.String(64)),
        sa.Column("request_id", sa.String(64)),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )

    op.bulk_insert(
        sa.table("roles", sa.column("id", sa.Uuid), sa.column("code", sa.String), sa.column("name", sa.String)),
        [{"id": _uuid5(f"role:{code}"), "code": code, "name": name} for code, name in ROLES],
    )
    op.bulk_insert(
        sa.table("permissions", sa.column("id", sa.Uuid), sa.column("code", sa.String), sa.column("name", sa.String)),
        [{"id": _uuid5(f"perm:{code}"), "code": code, "name": name} for code, name in PERMISSIONS],
    )

    role_by_code = {code: _uuid5(f"role:{code}") for code, _ in ROLES}
    perm_by_code = {code: _uuid5(f"perm:{code}") for code, _ in PERMISSIONS}
    mapping: dict[str, list[str]] = {
        "user": ["platform.use"],
        "contributor": ["platform.use", "content.propose"],
        "expert": ["platform.use", "content.review"],
        "admin": [
            "platform.use",
            "content.propose",
            "content.review",
            "content.publish",
            "admin.users.manage",
        ],
    }
    role_permissions_table = sa.table(
        "role_permissions", sa.column("role_id", sa.Uuid), sa.column("permission_id", sa.Uuid)
    )
    op.bulk_insert(
        role_permissions_table,
        [
            {"role_id": role_by_code[role], "permission_id": perm_by_code[perm]}
            for role, perms in mapping.items()
            for perm in perms
        ],
    )


def downgrade() -> None:
    for table in (
        "audit_logs",
        "password_reset_tokens",
        "sessions",
        "user_preferences",
        "user_roles",
        "role_permissions",
        "permissions",
        "roles",
        "users",
    ):
        op.drop_table(table)

#!/usr/bin/env sh
set -eu

if [ "$#" -ne 1 ]; then
  echo "Usage: verify-backup-postgres.sh /backups/afrismart-...dump" >&2
  exit 2
fi

if [ -z "${POSTGRES_PASSWORD:-}" ]; then
  echo "POSTGRES_PASSWORD requis" >&2
  exit 1
fi

dump="$1"
case "$dump" in
  /backups/afrismart-*.dump) ;;
  *)
    echo "Le dump doit être un fichier Afrismart situé dans /backups" >&2
    exit 2
    ;;
esac

if [ "${dump%/*}" != "/backups" ] || [ ! -f "$dump" ]; then
  echo "Fichier de sauvegarde introuvable dans /backups" >&2
  exit 1
fi

checksum="${dump}.sha256"
if [ ! -f "$checksum" ]; then
  echo "Somme de contrôle introuvable : ${checksum}" >&2
  exit 1
fi

db_user="${POSTGRES_USER:-afri_smart}"
test_db="afrismart_restore_check_$(date -u +%Y%m%d%H%M%S)_$$"
database_created=false

cleanup_database() {
  if [ "$database_created" = true ]; then
    if ! PGPASSWORD="${POSTGRES_PASSWORD}" dropdb \
      --if-exists --force -h db -U "$db_user" "$test_db"; then
      echo "Impossible de supprimer la base de vérification ${test_db}" >&2
      return 1
    fi
    database_created=false
  fi
}

cleanup_on_exit() {
  result=$?
  trap - EXIT
  if ! cleanup_database; then
    result=1
  fi
  exit "$result"
}
trap cleanup_on_exit EXIT

(
  cd /backups
  PGPASSWORD="${POSTGRES_PASSWORD}" sha256sum -c "$(basename "$checksum")"
)
pg_restore --list "$dump" >/dev/null

PGPASSWORD="${POSTGRES_PASSWORD}" createdb \
  -h db -U "$db_user" -T template0 "$test_db"
database_created=true

PGPASSWORD="${POSTGRES_PASSWORD}" pg_restore \
  --exit-on-error \
  --no-owner \
  -h db \
  -U "$db_user" \
  -d "$test_db" \
  "$dump"

has_required_tables="$(
  PGPASSWORD="${POSTGRES_PASSWORD}" psql \
    --no-psqlrc \
    --set ON_ERROR_STOP=1 \
    --tuples-only \
    --no-align \
    -h db \
    -U "$db_user" \
    -d "$test_db" \
    --command "SELECT to_regclass('public.users') IS NOT NULL AND to_regclass('public.user_preferences') IS NOT NULL AND to_regclass('public.alembic_version') IS NOT NULL"
)"
if [ "$has_required_tables" != "t" ]; then
  echo "La sauvegarde restaurée ne contient pas les tables essentielles" >&2
  exit 1
fi

migration_version="$(
  PGPASSWORD="${POSTGRES_PASSWORD}" psql \
    --no-psqlrc \
    --set ON_ERROR_STOP=1 \
    --tuples-only \
    --no-align \
    -h db \
    -U "$db_user" \
    -d "$test_db" \
    --command "SELECT version_num FROM public.alembic_version"
)"
if [ -z "$migration_version" ]; then
  echo "La sauvegarde restaurée ne contient aucune version Alembic" >&2
  exit 1
fi

cleanup_database
trap - EXIT
echo "Sauvegarde vérifiée : restauration temporaire réussie (Alembic ${migration_version})."

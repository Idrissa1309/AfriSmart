#!/usr/bin/env sh
set -eu

if [ "$#" -ne 1 ]; then
  echo "Usage: restore-postgres.sh /backups/afrismart-...dump" >&2
  exit 1
fi

if [ -z "${POSTGRES_PASSWORD:-}" ]; then
  echo "POSTGRES_PASSWORD requis" >&2
  exit 1
fi

dump="$1"
sha256sum -c "${dump}.sha256"

PGPASSWORD="${POSTGRES_PASSWORD}" pg_restore \
  --clean \
  --if-exists \
  --no-owner \
  --dbname "postgresql://afri_smart:${POSTGRES_PASSWORD}@db:5432/afri_smart" \
  "${dump}"

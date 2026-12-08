#!/usr/bin/env sh
set -eu

if [ -z "${POSTGRES_PASSWORD:-}" ]; then
  echo "POSTGRES_PASSWORD requis" >&2
  exit 1
fi

stamp="$(date -u +%Y%m%dT%H%M%SZ)"
file="/backups/afrismart-${stamp}.dump"

PGPASSWORD="${POSTGRES_PASSWORD}" pg_dump \
  -h db \
  -U afri_smart \
  -d afri_smart \
  -Fc \
  -f "${file}"

sha256sum "${file}" > "${file}.sha256"
find /backups -maxdepth 1 -type f \
  \( -name 'afrismart-*.dump' -o -name 'afrismart-*.dump.sha256' \) \
  -mmin +10080 -delete
echo "${file}"

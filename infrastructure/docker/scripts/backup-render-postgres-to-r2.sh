#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

required_vars=(
  DATABASE_URL
  AGE_RECIPIENT
  AWS_ACCESS_KEY_ID
  AWS_SECRET_ACCESS_KEY
  R2_ACCOUNT_ID
  R2_BUCKET
)

for name in "${required_vars[@]}"; do
  if [[ -z "${!name:-}" ]]; then
    printf 'Variable requise absente : %s\n' "$name" >&2
    exit 2
  fi
done

for command_name in age aws date jq mktemp pg_dump pg_restore sha256sum; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    printf 'Commande requise introuvable : %s\n' "$command_name" >&2
    exit 127
  fi
done

if [[ ! "$R2_ACCOUNT_ID" =~ ^[[:xdigit:]]{32}$ ]]; then
  echo "R2_ACCOUNT_ID doit être l’identifiant Cloudflare de 32 caractères hexadécimaux." >&2
  exit 2
fi

if [[ "$R2_BUCKET" == */* || "$R2_BUCKET" == *[[:space:]]* ]]; then
  echo "R2_BUCKET doit être un nom de bucket, sans slash ni espace." >&2
  exit 2
fi

R2_PREFIX="${R2_PREFIX:-afrismart/postgres}"
case "$R2_PREFIX" in
  ""|/*|*/|*//*|*..*|*[!a-zA-Z0-9._/-]*)
    echo "R2_PREFIX doit être un préfixe relatif sûr, sans segment '..'." >&2
    exit 2
    ;;
esac

for name in DATABASE_URL AGE_RECIPIENT AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY R2_ACCOUNT_ID R2_BUCKET; do
  if [[ "${!name}" == *$'\n'* || "${!name}" == *$'\r'* ]]; then
    printf 'Valeur invalide pour la variable : %s\n' "$name" >&2
    exit 2
  fi
done

r2_endpoint="https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com"
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
filename="afrismart-${timestamp}.dump.age"
temp_dir="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/afrismart-backup.XXXXXXXX")"
trap 'rm -rf -- "$temp_dir"' EXIT

dump_path="${temp_dir}/${filename%.age}"
encrypted_path="${temp_dir}/${filename}"
checksum_path="${encrypted_path}.sha256"
export AWS_DEFAULT_REGION=auto
export AWS_EC2_METADATA_DISABLED=true
export PGCONNECT_TIMEOUT=30
export PGSSLMODE=require

pg_dump \
  --format=custom \
  --no-owner \
  --no-acl \
  --file "$dump_path" \
  --dbname "$DATABASE_URL"
pg_restore --list "$dump_path" >/dev/null

age \
  --recipient "$AGE_RECIPIENT" \
  --output "$encrypted_path" \
  "$dump_path"
rm -f -- "$dump_path"

(
  cd "$temp_dir"
  sha256sum "$filename" > "$(basename "$checksum_path")"
)

aws s3 cp \
  "$encrypted_path" \
  "s3://${R2_BUCKET}/${R2_PREFIX}/${filename}" \
  --endpoint-url "$r2_endpoint" \
  --region auto \
  --only-show-errors \
  --no-progress
aws s3 cp \
  "$checksum_path" \
  "s3://${R2_BUCKET}/${R2_PREFIX}/${filename}.sha256" \
  --endpoint-url "$r2_endpoint" \
  --region auto \
  --only-show-errors \
  --no-progress

cutoff_epoch=$(( $(date -u +%s) - 7 * 24 * 60 * 60 ))
objects_json="$(
  aws s3api list-objects-v2 \
    --bucket "$R2_BUCKET" \
    --prefix "${R2_PREFIX}/" \
    --endpoint-url "$r2_endpoint" \
    --region auto \
    --output json
)"
objects_tsv="$(printf '%s' "$objects_json" | jq -r '.Contents[]? | [.Key, .LastModified] | @tsv')"

while IFS=$'\t' read -r key last_modified; do
  [[ -n "$key" && -n "$last_modified" ]] || continue

  case "$key" in
    "${R2_PREFIX}"/afrismart-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]T[0-9][0-9][0-9][0-9][0-9][0-9]Z.dump.age|\
    "${R2_PREFIX}"/afrismart-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]T[0-9][0-9][0-9][0-9][0-9][0-9]Z.dump.age.sha256)
      ;;
    *)
      continue
      ;;
  esac

  object_epoch="$(date -u -d "$last_modified" +%s)"
  if (( object_epoch < cutoff_epoch )); then
    aws s3api delete-object \
      --bucket "$R2_BUCKET" \
      --key "$key" \
      --endpoint-url "$r2_endpoint" \
      --region auto \
      --output json >/dev/null
  fi
done <<< "$objects_tsv"

echo "Sauvegarde PostgreSQL chiffrée envoyée vers R2 ; rétention appliquée au préfixe dédié."

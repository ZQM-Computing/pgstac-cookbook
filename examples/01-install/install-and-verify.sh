#!/usr/bin/env bash
set -Eeuo pipefail

# Install pgSTAC into a disposable or explicitly selected database, then verify
# the resulting schema. The database account must have the privileges required
# by pypgstac (including extension and role creation on a fresh database).
: "${PGHOST:?Set PGHOST for the pypgstac migration command}"
: "${PGDATABASE:?Set PGDATABASE for the pypgstac migration command}"
: "${PGUSER:?Set PGUSER for the pypgstac migration command}"
: "${PGPORT:=5432}"
: "${PGSTAC_CONFIRM_TARGET:?Set PGSTAC_CONFIRM_TARGET to exactly PGHOST:PGPORT/PGDATABASE after confirming this is a disposable database}"
TARGET_ID="${PGHOST}:${PGPORT}/${PGDATABASE}"
if [[ "$PGSTAC_CONFIRM_TARGET" != "$TARGET_ID" ]]; then
  printf '%s\n' "ERROR: target confirmation mismatch. Expected PGSTAC_CONFIRM_TARGET=$TARGET_ID" >&2
  exit 2
fi
PGSTAC_VERSION="${PGSTAC_VERSION:-0.10.0}"

if ! command -v pypgstac >/dev/null 2>&1; then
  printf '%s\n' "ERROR: pypgstac is not installed. See the example README." >&2
  exit 127
fi
if ! command -v psql >/dev/null 2>&1; then
  printf '%s\n' "ERROR: psql is required for post-migration verification." >&2
  exit 127
fi

case "$PGSTAC_VERSION" in
  *[!0-9.]*|""|.*|*..*|*.) printf '%s\n' "ERROR: invalid PGSTAC_VERSION: $PGSTAC_VERSION" >&2; exit 2 ;;
esac

printf 'Migrating database to pgSTAC %s...\n' "$PGSTAC_VERSION"
pypgstac migrate --toversion "$PGSTAC_VERSION"

printf 'Verifying pgSTAC schema and core objects...\n'
psql -X -v ON_ERROR_STOP=1 <<'SQL'
DO $verify$
DECLARE
    relation_count integer;
    function_count integer;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'pgstac') THEN
        RAISE EXCEPTION 'pgstac schema was not created';
    END IF;

    IF to_regclass('pgstac.collections') IS NULL THEN
        RAISE EXCEPTION 'pgstac.collections is missing';
    END IF;

    IF to_regclass('pgstac.items') IS NULL THEN
        RAISE EXCEPTION 'pgstac.items is missing';
    END IF;

    SELECT count(*) INTO relation_count
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'pgstac' AND c.relkind IN ('r', 'p', 'v', 'm');

    SELECT count(*) INTO function_count
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'pgstac';

    IF relation_count < 2 THEN
        RAISE EXCEPTION 'pgstac schema has unexpectedly few tables/views: %', relation_count;
    END IF;

    IF function_count < 1 THEN
        RAISE EXCEPTION 'pgstac schema has no functions';
    END IF;

    RAISE NOTICE 'pgstac schema verified: % relations/views, % functions', relation_count, function_count;
END
$verify$;
SQL

printf '%s\n' "Install and structural verification succeeded."
printf '%s\n' "This check does not validate HTTP API behavior, item ingest/search semantics, backups, or production security."

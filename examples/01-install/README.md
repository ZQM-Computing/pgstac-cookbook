# Install and verify pgSTAC

This example applies a pinned pgSTAC migration target to a PostgreSQL database and checks that the expected schema, core tables, and database functions exist. It deliberately does not install or configure an HTTP API; pgSTAC is the database schema/function layer, while an API such as stac-fastapi-pgstac is a separate service.

## Requirements

- PostgreSQL 13 or newer
- PostGIS 3 or newer, `btree_gist`, and `unaccent`; the database host must provide the extension packages

PostgreSQL must be version 13 or newer. Install PostGIS 3 or newer, `btree_gist`, and `unaccent` on the database server before migration. PgSTAC requires PostGIS functions to be available in the `public` schema; a PostGIS extension installed into a separate schema is not supported. The migration role needs privileges to create/use the required extensions and pgSTAC roles/schema objects.
- Python 3.11+ and `pypgstac[migrations]==0.10.0`
- PostgreSQL client tools (`psql`)
- `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, and `PGPASSWORD` connection variables; a role with privileges required to install extensions, roles, and pgSTAC objects
- Explicit `PGSTAC_CONFIRM_TARGET` matching `PGHOST:PGPORT/PGDATABASE`; the script refuses to migrate without it

For a local disposable test database, use the CI workflow's PostGIS service or an isolated container. Do not point this example at production until backup/restore and privilege boundaries have been reviewed.

## Install the migration tool

Use a virtual environment so the pinned dependency does not change the host Python environment:

```bash
python -m venv .venv
. .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install 'pypgstac[migrations]==0.10.0' 'psycopg[binary]==3.2.9' 'psycopg-pool==3.2.6'
```

On Windows, activate the virtual environment with `.venv\\Scripts\\Activate.ps1` in PowerShell. The example script itself requires Bash and `psql`.

## Run

Set the connection URL for the verification query and the standard PostgreSQL environment variables used by the legacy `pypgstac migrate` command. Use shell quoting and a secret manager where appropriate; avoid putting credentials into committed files or shell history.

```bash
export PGHOST=localhost PGPORT=5432 PGUSER=postgres PGDATABASE=pgstac_disposable PGPASSWORD='local-only-password'
# Explicitly confirm the disposable target before any migration.
export PGSTAC_CONFIRM_TARGET="${PGHOST}:${PGPORT}/${PGDATABASE}"
export PGSTAC_VERSION=0.10.0
bash examples/01-install/install-and-verify.sh
```

Both `pypgstac` and `psql` use the same standard `PG*` connection environment, eliminating the prior split-target risk between `DATABASE_URL` and `PGHOST`/`PGDATABASE`. The script requires explicit `PGSTAC_CONFIRM_TARGET` matching `PGHOST:PGPORT/PGDATABASE` and refuses a mismatch before migration. This is an operator confirmation guard, not automatic proof that a database is disposable. The SQL check verifies schema, core tables, and function presence only.

## What this does not prove

A successful run is not proof of a functioning STAC API, valid Collection/Item ingest, search correctness, query performance, restore readiness, network isolation, or production security. Those need separate executable patterns and tests. API deployment is planned as a later pattern.

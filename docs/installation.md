# Installation and runtime prerequisites

## Required components

- PostgreSQL 13+ with PostGIS 3+, `btree_gist`, and `unaccent`, provisioned separately.

PostgreSQL must be version 13 or newer. Install PostGIS 3 or newer, `btree_gist`, and `unaccent` on the database server before migration. PgSTAC requires PostGIS functions to be available in the `public` schema; a PostGIS extension installed into a separate schema is not supported. The migration role needs privileges to create/use the required extensions and pgSTAC roles/schema objects.
- pgSTAC 0.10.0, installed via the pinned migration package/SQL path (not a PostgreSQL `.control` extension).
- Python 3.11+.
- `pypgstac[migrations]==0.10.0`.
- `psycopg[binary]==3.2.9`.
- `psycopg-pool==3.2.6`.
- Bash for the migration/verification script.

The only implemented pattern applies migrations and therefore requires elevated database privileges. Use a newly created disposable PostgreSQL/PostGIS database. The script uses one set of `PG*` connection variables for migration and SQL verification, and requires `PGSTAC_CONFIRM_TARGET` to exactly match `PGHOST:PGPORT/PGDATABASE`. This explicit operator confirmation reduces accidental target mismatch but cannot prove the target is disposable. Never point it at a production database.

## Isolated client environment

```bash
python3.11 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install 'pypgstac[migrations]==0.10.0' 'psycopg[binary]==3.2.9' 'psycopg-pool==3.2.6'
```

Windows PowerShell:
```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install 'pypgstac[migrations]==0.10.0' 'psycopg[binary]==3.2.9' 'psycopg-pool==3.2.6'
```

## Migration and verification boundary

Review `examples/01-install/install-and-verify.sh` and its README before execution. Both migration and verification use the same `PG*` connection variables. The script refuses to run without explicit target confirmation matching `PGHOST:PGPORT/PGDATABASE`. This is an operator guard, not proof of disposability. Never commit passwords. The script changes the database by applying migrations. After running against a disposable database, verify schema/tables/functions as documented. Drop only that disposable database after independently confirming its identity.

The later ingest/search/API patterns are design-only. Installing migration/client packages does not provision Postgres/PostGIS or install the stac-fastapi service.

**Status: exact Python migration/client pins documented; PostgreSQL/PostGIS provisioning and migration execution remain environment-specific and unverified here.**

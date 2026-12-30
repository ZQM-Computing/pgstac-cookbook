# pgSTAC Cookbook — install and validate a PostGIS-backed STAC catalog

<!-- ZQM-START -->
<!-- markdownlint-disable MD033 -->
<p align="center">
  <strong>ZQM Computing — Geospatial Engineering & Scientific Computing</strong><br>
  <a href="https://github.com/ZQM-Computing">ZQM Computing</a>
</p>
<!-- markdownlint-enable MD033 -->
<!-- ZQM-END -->

![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)


## Purpose and scope

A **pgSTAC cookbook** for running a STAC catalog inside PostGIS and serving it with stac-fastapi. Patterns are drawn from the ZQM fleet's running pgSTAC 0.10.0 installs (migration-SQL install, 26 tables and 186 functions) and stac-fastapi.pgstac 7.1.0 APIs (verified `/collections` and `/openapi.json` on Node-1 and Node-3) (as of Oct 2026; verify against the current fleet). It is intended for geospatial data engineers who catalog imagery and need a queryable API over it; validate each pattern against your own data, software versions, and operating environment before adopting it.

Geospatial data engineers and platform builders who run a STAC API against their own Postgres instead of a hosted catalog, and who want ingest and search patterns they can rerun.

## Status

**Status:** Active, public — first executable install pattern implemented. CI targets pgSTAC 0.10.0 using the published pypgstac migration extra and verifies core schema objects; the live integration result is established by the workflow run, not by documentation alone.

**What this repository is:** pgSTAC patterns — catalog installation, collection/item ingest, search, and stac-fastapi deployment.

**What it contributes:** Part of the ZQM Computing geospatial portfolio. The umbrella index for the series is [geospatial-cookbooks](https://github.com/ZQM-Computing/geospatial-cookbooks).

**Standing:** This repository is maintained independently. Automated checks cover only the paths and environments configured in its workflows; they do not establish production readiness or operational certification.

## Installation

See [docs/installation.md](docs/installation.md) for software setup, platform prerequisites, and verification boundaries.

## Prerequisites

- Postgres with PostGIS (see [postgis-cookbook](https://github.com/ZQM-Computing/postgis-cookbook))
- pgSTAC 0.10.0 (installed via migration SQL — there is no `.control` extension file in the source)
- stac-fastapi.pgstac 7.1.0 (Python virtual environment, served with uvicorn)
- Python 3.11+
- Bash

## Quickstart

Pattern 01 is the only implemented install pattern. Use a **disposable PostgreSQL/PostGIS database** first; the migration requires elevated database privileges and is not a read-only operation. Review [the install runbook](examples/01-install/README.md), create a virtual environment, install the pinned migration/client dependencies, and set the connection variables for that disposable database:

```bash
python -m venv .venv
. .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install 'pypgstac[migrations]==0.10.0' 'psycopg[binary]==3.2.9' 'psycopg-pool==3.2.6'
export PGHOST=localhost PGPORT=5432 PGUSER=postgres PGDATABASE=pgstac_disposable PGPASSWORD='local-only-password'
# Explicitly confirm the disposable target before any migration.
export PGSTAC_CONFIRM_TARGET="${PGHOST}:${PGPORT}/${PGDATABASE}"
export PGSTAC_VERSION=0.10.0
bash examples/01-install/install-and-verify.sh
```

Expected result: the script applies the pinned pgSTAC migration and verifies the `pgstac` schema, core `collections` / `items` tables, and expected functions. This confirms structural presence only; it does not create an HTTP API or prove ingest/search correctness. Both migration and verification use the same standard `PG*` connection variables; the script requires explicit target confirmation before migration. This is an operator guard, not proof of disposability. Use a dedicated disposable database and secret-managed credentials. Cleanup by dropping only the disposable database after confirming its identity; do not point this example at production without backup/restore and privilege review.

## Examples / Patterns

### Patterns

| # | Example | Status | What it demonstrates |
|---|---------|--------|----------------------|
| 01 | [01-install](examples/01-install/README.md) | Implemented | Apply pgSTAC 0.10.0 migrations to a target database and verify the schema, core collections/items tables, and function presence. |
| 02 | [02-ingest](examples/02-ingest/README.md) | Written — design-only, gate 1 target | Ingesting collections and items, including bulk ingest patterns |
| 03 | [03-search](examples/03-search/README.md) | Written — design-only, gate 1 target | STAC search: bbox, datetime, and query filters against the API |
| 04 | [04-fastapi-deploy](examples/04-fastapi-deploy/README.md) | Written — design-only, gate 1 target | Deploying stac-fastapi.pgstac as a service, with settings and docs endpoints |
| 05 | [05-titiler-pairing](examples/05-titiler-pairing/README.md) | Written — design-only, gate 1 target | Pairing the catalog with TiTiler tile and statistics endpoints (see titiler-cookbook) |
| 06 | [06-full-workflow](examples/06-full-workflow/README.md) | Written — design-only, gate 1 target | End-to-end: install → ingest → search → serve |

### Repository layout

```text
pgstac-cookbook/
├── examples/          # pattern passes, landing in follow-up work
├── README.md
└── LICENSE
```

## Validation

### Validation

The implemented install pattern applies pgSTAC 0.10.0 migrations and checks schema, core table, and function presence. The configured CI workflow targets the pinned migration dependency and a disposable PostGIS service; inspect the current commit's Actions run for actual execution status. These checks do not prove a functioning STAC API, valid Collection/Item ingest, search correctness, query performance, restore readiness, network isolation, or production security. The remaining patterns are design-only until their own runtime evidence exists.

## Coordinate reference systems and spatial semantics

### Coordinate reference systems and spatial semantics

STAC Item geometry and spatial extents use WGS 84 longitude/latitude coordinates (longitude-first CRS84 semantics). Raster asset coordinate systems are separate metadata and must not be inferred from the Item geometry. Preserve the asset's declared CRS and projection metadata, and reproject deliberately before spatial operations that require projected linear units. The install pattern itself does not transform data or validate asset georeferencing.

## Data provenance and licensing

### Data provenance and licensing

The CI database is disposable and uses synthetic test data; local ingest patterns must identify whether supplied items/assets are synthetic or real. For real imagery, preserve provider, collection/item identifiers, acquisition time, asset href/checksum, source license, CRS/projection metadata, and processing lineage. Repository code is MIT-licensed; pgSTAC, PostgreSQL/PostGIS, stac-fastapi, imagery, and provider APIs retain their own licenses and terms.

## Performance and operational limits

### Performance and operational limits

Pattern 01 verifies schema installation structure; it does not benchmark ingest throughput, search latency, index selectivity, storage growth, concurrent API traffic, or catalog-scale behavior. The remaining ingest, search, deployment, TiTiler-pairing, and full-workflow patterns are design-only. Capacity and query tuning must be measured against the target catalog, database configuration, and asset store.

## Security

### Security

Use a dedicated database role with only the migration or runtime privileges needed for the relevant operation; do not reuse a superuser for an exposed service. Keep database URLs and passwords out of committed files, shell history, logs, and issue reports. Restrict database network access, require TLS where appropriate, and review backups, restore procedures, role ownership, and extension privileges before production use. A successful schema check does not establish network isolation or production security.

## Relationships

### Relationships

- **Database dependency:** [PostGIS cookbook](https://github.com/ZQM-Computing/postgis-cookbook) covers the PostgreSQL/PostGIS foundation used by pgSTAC.
- **Catalog/API documentation:** [STAC cookbook](https://github.com/ZQM-Computing/stac-cookbook) covers STAC catalog/item concepts; the planned API patterns are separate from the implemented schema install.
- **Raster serving relationship:** [TiTiler cookbook](https://github.com/ZQM-Computing/titiler-cookbook) documents a planned integration with pgSTAC; the pairing is not implemented here.
- **Documentation relationship:** [geospatial-cookbooks](https://github.com/ZQM-Computing/geospatial-cookbooks) is an index, not a runtime dependency.

### More from this series

- [stac-cookbook](https://github.com/ZQM-Computing/stac-cookbook) — STAC catalog creation, item validation, search API, bulk ops
- [titiler-cookbook](https://github.com/ZQM-Computing/titiler-cookbook) — Dynamic map tiles, STAC endpoints, and cloud-native raster serving from COGs
- [postgis-cookbook](https://github.com/ZQM-Computing/postgis-cookbook) — PostGIS SQL examples: spatial indexing, joins & KNN, SRID management, vector tiles, data quality, partitioning

## Maintenance

### Maintenance

Maintained independently by ZQM Computing. The implemented migration target is pgSTAC 0.10.0 with Python 3.11+ and the pinned `pypgstac[migrations]` package; the workflow's PostgreSQL/PostGIS service is disposable. Revalidate migration compatibility before changing pgSTAC or database versions. Treat current Actions results as commit-specific evidence.

### Roadmap

- First pattern pass: install + ingest (01, 02)
- Second pass: search + deployment (03, 04)
- Pairing pass (05) with titiler-cookbook, once real imagery ingest is proven on the fleet

## Contributing

A contributing guide lands with the first pattern pass. Report security issues to <zqmcomputing@gmail.com> — please do not open a public issue for those.

## License

MIT — see [LICENSE](LICENSE). Third-party software and datasets retain their own terms.

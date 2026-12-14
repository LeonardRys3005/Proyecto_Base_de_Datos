# Law-firm case management database (PostgreSQL) — Bases de Datos, ESCOM-IPN

[![CI](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/actions/workflows/ci.yml/badge.svg)](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/actions/workflows/ci.yml)

## Run it (one command)

```bash
docker compose up --build
```

You should see, in this order: PostgreSQL becomes healthy → the `pruebas` service prints `TODO BIEN: N pasos sin errores.` (it rebuilds the database, loads the data and runs every test) → the web app starts at <http://localhost:8000> (user `despacho`, password `cambiar_esto`; test credentials, see `.env.example`).
To run only the tests (this is what CI does): `docker compose run --build --rm pruebas` — exits non-zero if anything fails.

**Expose the web app to the internet with ngrok:** put your token in `.env` (`NGROK_AUTHTOKEN=...`), **change `WEB_PASSWORD`**, and run `docker compose --profile publico up --build`; the public HTTPS URL appears at <http://localhost:4040>. The data is synthetic, but the app is still protected with HTTP Basic auth and CSRF tokens.

The test credentials in `.env.example` are for local use only. Copy it to `.env` (ignored by git) and change them before exposing anything.

> **Last clean-clone verification:** `[COMPLETAR por quien lo pruebe: fecha, identificador de la confirmación y resultado]`

## What is in this repository

Case-management database for a small civil/family law firm in Mexico City (no billing). **All data is synthetic** (`db/seed/generar_datos.py`, fixed seed; see `docs/fuente.md` for why no public dataset exists). The documentation is in Spanish.

| Path | Contents |
|---|---|
| `compose.yaml`, `Dockerfile` | db + tests + web (+ optional ngrok) |
| `db/migrations/` | `001`…`006`: schema, domain checks, triggers, stored procedures, views, roles and grants |
| `db/seed/`, `db/poblar/` | synthetic data (CSV), repeatable all-or-nothing bulk load with `\copy` |
| `db/recrear-base.sh` | drops and recreates the whole database (idempotent) |
| `app/` | Flask web app (list, detail, **registration form**, activities, close case) |
| `consultas/`, `consultas.md` | 30 SQL queries by topic + 3 individual ones, with results |
| `calculo/`, `algebra/`, `relax/` | relational calculus, relational algebra, RelaX group exporter |
| `normalizacion/` | functional dependencies, normal forms, decomposition demo |
| `portabilidad/` | the schema ported to SQLite and compared with PostgreSQL |
| `rendimiento/` | `EXPLAIN ANALYZE` with and without an index (200,000 rows) |
| `asignado/` | assigned project (CDMX water data warehouse); `asignado/mejoras/` = the three implemented improvements with before/after output |
| `portafolio/` | course portfolio for the group repository (`proyectos/GRUPO/EQUIPO/`), PR text in English and the delivery checklist |
| `tests/` | every test; `tests/correr-todo.sh` runs all of them |
| `docs/` | domains, references, permissions, triggers & procedures, **architecture diagram** (`docs/arquitectura.png`) |
| `evidencias/`, `permisos/` | output of the last run |

Architecture: `docs/arquitectura.png` (source: `docs/arquitectura.mmd`).

## Without Docker

PostgreSQL 16, `psql`, Python 3.12 with `pip install -r app/requirements.txt`:

```bash
cp .env.example .env
export PGHOST=localhost PGPORT=5432     # your server; ADMIN_DB_USER must be a superuser
./tests/correr-todo.sh                   # rebuilds the DB and runs everything
APP_DB_PASSWORD=... WEB_PASSWORD=... python3 app/app.py
```

## Pending items for the author

https://youtu.be/rR3nHCo7K6k 

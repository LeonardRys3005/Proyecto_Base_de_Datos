# Original project · Law-firm case management database

<!-- Replace LeonardRys3005, Proyecto_Base_De_Datos and every FILL IN before submitting. -->

A PostgreSQL database and web application that a small civil/family law firm in Mexico City uses to track cases, parties, filings, legal deadlines and hearings. All data is synthetic (260 cases, 400 parties, 1,623 filings, 397 hearings).

## Run and verify

- **Tested environment.** PostgreSQL 16 (Docker image `postgres:16-alpine`), Python 3.12, Flask 3.1.3 + gunicorn 23, Docker Compose. Ports: web `8000`, database `5434`, ngrok panel `4040`. Prerequisite: Docker Desktop.
- **Setup.**
  ```bash
  git clone https://github.com/LeonardRys3005/Proyecto_Base_De_Datos && cd Proyecto_Base_De_Datos && git checkout v1.0-final
  cp .env.example .env          # test credentials; change WEB_PASSWORD and SECRET_KEY before exposing anything
  docker compose run --build --rm pruebas   # rebuilds the DB (migrations 001-006), loads the data and runs 23 checks; must end with "TODO BIEN: 23 pasos sin errores."
  docker compose up --build                 # web app at http://localhost:8000
  docker compose --profile publico up --build   # optional: public HTTPS URL through ngrok (needs NGROK_AUTHTOKEN in .env)
  ```
  Sample configuration with placeholders: [`.env.example`](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/.env.example). Real credentials are never committed (`.env` is git-ignored).
- **Submitted revision.** [Source tree at tag `v1.0-final`](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final).
- **Public demo.** [Public application](https://pushcart-encrust-cement.ngrok-free.dev/) (ngrok tunnel; the URL changes every run, so it is only live while recording or grading) and [GitHub Pages](https://leonardrys3005.github.io/Proyecto_Base_de_Datos/) (landing page: problem, diagrams, repository). The landing page is static; registration needs the backend. To verify that the online database saved a record: register a case in `/registro`, then run `docker compose exec db psql -U despacho_admin -d despacho -c "SELECT id_asunto, num_expediente, estado FROM asunto ORDER BY id_asunto DESC LIMIT 3;"` and match the expediente number.

<p>
  <a href="#partial-1"><img alt="See Partial 1" src="https://img.shields.io/badge/Partial%201-6F1D46?style=for-the-badge"></a>
  <a href="#partial-2"><img alt="See Partial 2" src="https://img.shields.io/badge/Partial%202-6F1D46?style=for-the-badge"></a>
  <a href="#partial-3"><img alt="See Partial 3" src="https://img.shields.io/badge/Partial%203-6F1D46?style=for-the-badge"></a>
  <a href="../README.md"><img alt="Back to the portfolio" src="https://img.shields.io/badge/Portfolio-116466?style=for-the-badge"></a>
</p>

## Partial 1

- **Project idea.** A small law firm tracks its cases in spreadsheets and notebooks, so legal deadlines expire unnoticed, hearings get scheduled on non-working days and nobody has a single record of which lawyer handles which case. The database serves the lawyers and the person who coordinates the firm. Scope: courts, lawyers, parties (individuals and companies), cases (civil or family), filings, deadlines and hearings. Out of scope: fees and billing, scanned documents, user accounts beyond a shared password.
- **Models.** [ER diagram](docs/img/parcial-1/01-er.png), [EER diagram](docs/img/parcial-1/02-eer.png) and [complete relational model](docs/img/parcial-1/03-relacional.png) (17 tables). [Editable diagrams](docs/diagrams/) (`er-chen.drawio`, `eer-chen.drawio`, `relacional.mmd`). [Schema script that was run](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/db/migrations/001-esquema.sql). How every EER element was converted, with completeness and disjointness of each generalization and where each rule is enforced: [conversion notes](docs/conversion-relacional.md).
- **Published landing page.** [Landing page on GitHub Pages](https://leonardrys3005.github.io/Proyecto_Base_de_Datos/) and the [source tree at the revision submitted for this partial](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final).

### Evidence for Partial 1

| Screenshot | What it verifies |
| --- | --- |
| [ER diagram](docs/img/parcial-1/01-er.png) | Entities, relationships and cardinalities of the law-firm domain |
| [EER diagram](docs/img/parcial-1/02-eer.png) | Specializations of Party and Case (disjoint, total), weak entities and the aggregation |
| [Relational model](docs/img/parcial-1/03-relacional.png) | Tables, keys and correspondence with the EER model |
| [Public landing page](docs/img/parcial-1/04-landing-publica.png) | Published introductory page at its public URL |

## Partial 2

- **Public application connected to the DBMS.** [Application for this partial](https://pushcart-encrust-cement.ngrok-free.dev/). Verified from outside the local network (phone on mobile data): form `/registro` → Flask backend → stored procedure `registrar_asunto` → PostgreSQL. Test record: expediente 426/2026, matched by key in the SELECT below.
- **Architecture.** [Diagram of the actual deployment](docs/img/parcial-2/architecture.png) (editable source: [`arquitectura.mmd`](docs/diagrams/arquitectura.mmd)). Browser → ngrok HTTPS tunnel (the only Internet entry point) → `web` container (Flask + gunicorn) → `db` container (PostgreSQL 16) on Docker's private network; the DBMS is not published to the Internet. A `pruebas` container rebuilds and tests the database before the web app starts.
- **Schema.** [Updated relational diagram](docs/img/parcial-1/03-relacional.png), [migrations and test data](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final/db), [normalization and integrity rationale](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/normalizacion/normalizacion.md) (dependencies, candidate keys, 3NF and BCNF checks, lossless decomposition). Tables used by a registration: `asunto`, `juicio_civil` or `juicio_familiar`, `intervencion` and `participacion`, keyed by `id_asunto`. Relational algebra and SQL compared in RelaX: [`algebra/algebra.md`](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/algebra/algebra.md), [`relax/consultas-relax.txt`](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/relax/consultas-relax.txt).
- **Verification.** [Verification SQL](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/docs/verificacion-registro.sql): the expediente number submitted in the app matches the row returned by the SELECT.

### Evidence for Partial 2

| Screenshot | What it verifies |
| --- | --- |
| [Public application entry screen](docs/img/parcial-2/01-app-entrada.png) | Entry screen with the public URL visible |
| [Registration flow](docs/img/parcial-2/02-app-registro.png) | Submitted test record and its identifier |
| [Backend connection to the DBMS](docs/img/parcial-2/03-backend-sgbd.png) | Working connection (`/salud`) with credentials out of view |
| [SELECT for the same record](docs/img/parcial-2/04-select-registro.png) | Stored key and fields match the submitted record |

[Architecture diagram](docs/img/parcial-2/architecture.png) (attached separately from the four screenshots).

## Partial 3

- **Finished application.** [Final public application](https://pushcart-encrust-cement.ngrok-free.dev/) and [submitted revision](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final). The final version lets the firm register a case (civil or family) with its parties and lawyers, record filings that open legal deadlines, see upcoming hearings and urgent deadlines on a dashboard, and close a case. The database rejects invalid data: malformed CURP/RFC/postal code, hearings on non-working days, and any attempt to delete data with the application role (it has no `DELETE` privilege).
- **Reproduction.** [Final schema and scripts](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final/db), [queries and tests for Practices 4–11](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final/tests) (23 automated steps), [automated checks](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/actions). Using test data: (1) open `/registro`, choose an individual client, enter the test CURP `PEGJ800101HDFRRN09` and an unused case number, and save → "Asunto registrado (id N)"; (2) repeat with the invalid CURP `ABC123` → nothing is saved and the app shows the `CHECK` violation message. Practice material: [`docs/`](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final/docs) (domains, referential integrity, triggers and procedures, views, permissions), [`rendimiento/`](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final/rendimiento) (index experiment, ~20 ms → ~0.3 ms), [`portabilidad/`](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final/portabilidad) (SQLite port). Practice 12: FILL_IN or "not worked".
- **Final models.** The design changed after Partial 1 (domain constraints, triggers, audit table `bitacora_asunto`, derived column `asunto.total_actuaciones`). [Editable](docs/diagrams/) and [exported](docs/img/parcial-1/03-relacional.png) models; implemented schema: [`001`–`006` migrations](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/tree/v1.0-final/db/migrations). FILL_IN: if you redrew the relational model after adding `bitacora_asunto`, replace the images and say so here.
- **Demo.** [Complete project demo on YouTube](FILL_IN_YOUTUBE_URL?t=0) (up to 15 minutes; one video covering both projects: this project starts at 00:00).
- **Completed extras.** SQL injection lab: FILL_IN or "not done" (the app only uses parameterized queries and stored procedures). Data cube: FILL_IN or "not done".

### Evidence for Partial 3

Five distinct screenshots of the working final application.

| Screenshot | What it verifies |
| --- | --- |
| [Public entry screen](docs/img/parcial-3/01-inicio.png) | Access to the final system through the public URL (dashboard) |
| [Registration](docs/img/parcial-3/02-registro.png) | Successful submission of a new case |
| [Query](docs/img/parcial-3/03-consulta.png) | Case list filtered by court, subject or status |
| [Report](docs/img/parcial-3/04-reporte.png) | Case detail summary: parties, lawyers, hearings and filings with deadlines |
| [Validation](docs/img/parcial-3/05-validacion.png) | Invalid CURP rejected with test data |

## Contributions and credits

| Team member | Contribution | Evidence |
| --- | --- | --- |
| Leonardo Joel Reyes González | One-person team: design (ER/EER/relational), DDL, synthetic data, triggers and procedures, web app, tests, deployment and documentation (Partials 1–3) | [Commits](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/commits/main) |

Data are synthetic (generated by `db/seed/generar_datos.py` with a fixed seed). Libraries: Flask (BSD-3), psycopg2 (LGPL), gunicorn (MIT), PostgreSQL (PostgreSQL License), ngrok (service). No third-party datasets.

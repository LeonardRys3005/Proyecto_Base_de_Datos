<!-- Copy the title and body into the Pull Request on GitHub. Replace every [FILL IN]. -->

## Title
Portfolio: Group 3CV2 / Team Despacho IT – Law-firm case management DB + CDMX water data warehouse

## Description
### Summary
Single portfolio submission for the three partial deliveries, with evidence for both projects in `proyectos/3CV2/Despacho-IT/`:

- **Own project – Law-firm case management (PostgreSQL 16, Flask, Docker, ngrok).** Civil/family law firm in Mexico City: courts, lawyers, parties (natural/legal persons), cases, hearings, filings and deadlines. Synthetic data. ER/EER, relational conversion (with total/disjoint generalizations and where each rule is enforced), normalization, relational algebra/calculus checked in RelaX, triggers, stored procedures, views, role-based permissions, transactions, performance tests, SQLite port, public web app, architecture diagram.
- **Assigned project – CDMX water-consumption data warehouse** (fork of `gabrielhuav/Data_Warehouse_IJCOPI`; manuscript "Agua · v3 con grafo"). Article reading, relational algebra for 3 queries, normal forms of the dimensions, and **three implemented improvements** (domain CHECK constraints, a single-grain view that fixes the 70,886 vs 10,641 row grain finding, and a read-only role), each with a before/after comparison.

### Entry points
- Team README (portfolio cover): `proyectos/3CV2/Despacho-IT/README.md`
- Original project: `proyectos/3CV2/Despacho-IT/propio/README.md`
- Assigned project: `proyectos/3CV2/Despacho-IT/principal/README.md`
- Code and SQL (exact version): [FILL IN link to tag `v1.0-final`]; assigned-project fork: [FILL IN link]
- Demo video(s) with timestamps for both projects: [FILL IN once published; also listed in the README]

### How to test
```bash
git clone https://github.com/LeonardRys3005/Proyecto_Base_de_Datos && cd Proyecto_Base_de_Datos && git checkout v1.0-final
cp .env.example .env
docker compose run --build --rm pruebas   # rebuilds the DB, loads data, runs 23 checks; must end with "TODO BIEN: 23 pasos sin errores"
docker compose up --build                 # web app on http://localhost:8000 (test credentials in .env.example)
```
Assigned-project improvements (run against a copy of the warehouse):
```bash
cd asignado/mejoras && ./ejecutar-mejoras.sh data_warehouse   # output saved in salida.txt
```
No credentials are committed: `.env` is git-ignored and `.env.example` holds test values only.

### Contributions
| Member | Contribution |
|---|---|
| [FILL IN name] | One-person team: all design, implementation, tests, deployment, article reading and improvements. |

### Notes for reviewers
- Docker and the ngrok tunnel were verified by the author on their own machine: [FILL IN]; the SQL, data load, tests and app were also run directly against PostgreSQL 16.
- Totality of the two generalizations is enforced by the registration procedure and verified by queries, not by a declarative constraint (documented in the sheet).

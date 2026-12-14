# Assigned project · CDMX water-consumption data warehouse

<!-- Replace LeonardRys3005, Proyecto_Base_de_Datos and every FILL IN before submitting. -->

Dimensional (star schema) data warehouse of water consumption by neighborhood and climate in Mexico City, from the repository `gabrielhuav/Data_Warehouse_IJCOPI` and the manuscript "Agua · manuscrito v3 con grafo".

## Run and verify

- **Tested environment.** PostgreSQL 16 (warehouse loaded from the repository's `warehouse/` folder), psql or pgAdmin. The improvements need a superuser-level role to create the read-only role. Default port in the repository's Docker setup: 5433.
- **Setup.**
  ```bash
  git clone https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI && cd Data_Warehouse_IJCOPI
  git checkout b7ca7c73abbb60805320920d38dc73883f05c868   # the submitted revision (commit with the three improvements)
  # start the warehouse as the repository's README explains (Docker), then:
  cd warehouse/mejoras
  ./ejecutar-mejoras.sh data_warehouse     # works on a COPY of the database; output in salida.txt
  ```
  Each script can also be run alone: `psql -d <db> -v dbname=<db> -v lectura_pass=<password> -f m1-restricciones-dominio.sql` (same for `m2` and `m3`). The password is a placeholder you choose; it is not stored in the repository.
- **Submitted revision.** [Fork at the submitted tag](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/tree/b7ca7c73abbb60805320920d38dc73883f05c868) (upstream revision: [`a37e5ac`](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/commit/a37e5ac6d3945914dfb94f504556737cb94c62b7) of `gabrielhuav/Data_Warehouse_IJCOPI`).
- **Public demo.** [GitHub Pages](https://leonardrys3005.github.io/Data_Warehouse_IJCOPI/ijcopi/mapa-zm.html?ind=m_litros) (interactive water-consumption map of the repository's site). The SQL queries and the three improvements need the DBMS and do not run on GitHub Pages: reproduce them with the commands above.

<p>
  <a href="#partial-1"><img alt="See Partial 1" src="https://img.shields.io/badge/Partial%201-6F1D46?style=for-the-badge"></a>
  <a href="#partial-2"><img alt="See Partial 2" src="https://img.shields.io/badge/Partial%202-6F1D46?style=for-the-badge"></a>
  <a href="#partial-3"><img alt="See Partial 3" src="https://img.shields.io/badge/Partial%203-6F1D46?style=for-the-badge"></a>
  <a href="../README.md"><img alt="Back to the portfolio" src="https://img.shields.io/badge/Portfolio-116466?style=for-the-badge"></a>
</p>

## Partial 1

- **Download.** [Original repository](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI) and the [commit you downloaded](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/commit/a37e5ac6d3945914dfb94f504556737cb94c62b7). [Fork](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI).
- **Original reading.** [Original article (base manuscript v0)](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/paper/ijcopi/dw_agua_IJCOPI_v0_base.docx). Title: *Territorial Information Retrieval from Heterogeneous Open Data through the Construction of a Data Warehouse for Water Management in Mexico City*. Authors: Eduardo Uriel Velázquez Arrieta, Omar Fernando Pulido Morales, Emilio García López, Clara Aide Hernández Martínez and Gabriel Hurtado Avilés (ESCOM-IPN). Source: conference version presented at ICOKG 2026 (in press; no DOI available). APA 7: Velázquez Arrieta, E. U., Pulido Morales, O. F., García López, E., Hernández Martínez, C. A., & Hurtado Avilés, G. (in press). *Territorial information retrieval from heterogeneous open data through the construction of a data warehouse for water management in Mexico City*. ICOKG 2026. Problem: the open water-consumption data of Mexico City's utility (SACMEX) is scattered and cannot be queried by territory, so the paper builds a data warehouse to retrieve it by borough and neighbourhood. Data: 70,886 consolidated consumption records, 1,553 neighbourhoods, first semester of 2019. Model: an ETL process into a star schema, an RDF knowledge graph generated with an R2RML mapping, and a static deployment on GitHub Pages. Result: the boroughs of Cuauhtémoc and Miguel Hidalgo lead the total consumption (Table 3 of the paper) and the borough totals are reproduced by the warehouse ([comparison](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/asignado/README.md)).
- **Practice 1 readings.** [Reading list with APA 7 citations](docs/lecturas-practica-1.md).
- **Reconstructed model.** [Warehouse schema and normal forms](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/normalizacion/almacen-y-formas-normales.md) and [data survey](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/asignado/levantamiento.md).

### Evidence for Partial 1

| Screenshot | What it verifies |
| --- | --- |
| [Original article](docs/img/parcial-1/01-articulo-original.png) | Title, authors, and DOI or publication source |
| [Original repository and revision](docs/img/parcial-1/02-repositorio-revision.png) | Project location and the commit or tag downloaded |
| [Downloaded folder](docs/img/parcial-1/03-carpeta-descargada.png) | Project files on the computer |
| [Source, data, or schema](docs/img/parcial-1/04-fuente-datos-esquema.png) | Where the repository or article shows the data and database |

## Partial 2

- **Updated article.** [Updated manuscript "Agua · manuscrito v3 con grafo"](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/paper/ijcopi/dw_agua_IJCOPI_v3_grafo.docx). APA 7: Hurtado Avilés, G., Velázquez Arrieta, E. U., Pulido Morales, O. F., García López, E., Hernández Martínez, C. A., & Zagal Flores, R. E. (2026). *Territorial information retrieval from heterogeneous open data: Extending a water data warehouse from Mexico City to its metropolitan area* [Unpublished manuscript]. Escuela Superior de Cómputo, Instituto Politécnico Nacional. Corresponding code and data revision: [repository commit](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/commit/a37e5ac6d3945914dfb94f504556737cb94c62b7) (`paper/ijcopi/dw_agua_IJCOPI_v3_grafo.docx`). Comparison with the Partial 1 reading: see below.
  - **Problem.** The first paper asked how to make the open water data of Mexico City searchable by territory. Version 3 keeps that, but adds two questions: how much of the city's water the billed volumes really represent, and what happens when the warehouse grows from the city to its whole metropolitan area.
  - **Data.** Same 70,886 consumption records, now compared against the 2020 Census population. For the metropolitan extension the paper integrates 62 verified files into a warehouse of 2.79 million rows and 45 tables, covering 63 municipalities (16 boroughs, 45 in the State of Mexico and 2 in Hidalgo).
  - **Method.** The ETL, the star schema and the R2RML graph are still there. New in v3: a per-inhabitant analysis (Section 5.3), a sensitivity analysis of the atypical-consumption score (5.5 and 5.6), a municipal dimension shared with the original facts, and a metropolitan knowledge graph with neighbourhood adjacency as graph traversal.
  - **Result.** The ranking changes when it is per inhabitant: Benito Juárez goes from third to first with 126.5 litres per person per day, and Gustavo A. Madero from fourth to tenth. The atypical-consumption score finds 82 % of injected spikes but only 2 % of drops, and on the real data none of the 15 neighbourhoods it lists is below its borough mean. 29 neighbourhoods have no billed volume at all in the semester.
- **Local clones.** One screenshot per team member, identified with the GitHub username (one-person team).
- **Relational algebra and SQL.** [Three queries](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/asignado/consultas-asignado.md): question, algebraic expression, operator tree, runnable SQL and results from the database set up locally; checked in RelaX ([group and expressions](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/asignado/relax)).
- **Relational model or normalization.** [Normalization analysis](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/normalizacion/almacen-y-formas-normales.md): `dim_tiempo` is in 2NF with the transitive dependency `mes → bimestre` kept on purpose (it lets queries group by bimester without calculation); `dim_ubicacion` does not satisfy `colonia → alcaldía` because 54 neighborhood names appear in more than one borough, so the key is `id_ubicacion`; fact tables keep their foreign keys (0 orphan facts).
- **Proposed improvements.** [Issues](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/issues) (texts ready to paste in [`docs/issues-propuestas.md`](docs/issues-propuestas.md)): each states the limitation, the proposed change and how it will be verified.

### Evidence for Partial 2

| Screenshot | What it verifies |
| --- | --- |
| [Updated article](docs/img/parcial-2/01-articulo-actualizado.png) | Identity and version of the manuscript used |
| [Repository cloned by LeonardRys3005](docs/img/parcial-2/clon-LeonardRys3005.png) | Repository cloned on this team member's own computer |
| [Relational algebra query and result](docs/img/parcial-2/consulta-01.png) | Executed expression and its result (queries 2 and 3: `consulta-02.png`, `consulta-03.png`) |
| [Relational model or normalization](docs/img/parcial-2/modelo-o-normalizacion.png) | Project schema or analysis of the normal forms |

## Partial 3

- **Implementation.** Three improvements built on the Partial 2 proposals ([details and before/after tables](docs/mejoras.md)): M1 domain constraints, M2 single-grain view, M3 read-only role. Scripts: [`docs/mejoras/`](docs/mejoras/) (copy in the fork at `warehouse/mejoras/`, commit `b7ca7c7`).
- **Verification.** Same warehouse data before and after each change (70,886 facts). Recorded output: [`salida.txt`](docs/mejoras/salida.txt). Reproduce with `./ejecutar-mejoras.sh data_warehouse`.
- **Final models.** The schema did not change: the improvements add constraints, one view and one role. Editable and exported models: the [normalization analysis](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/normalizacion/almacen-y-formas-normales.md) maps to the implemented schema; the view `v_consumo_colonia_bimestre` is defined in [`m2-vista-grano-colonia.sql`](docs/mejoras/m2-vista-grano-colonia.sql).
- **Demo.** [Submitted revision](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/tree/b7ca7c73abbb60805320920d38dc73883f05c868), [complete project demo on YouTube](FILL_IN_YOUTUBE_URL?t=FILL_IN_SECONDS) (same video as the original project; this demo starts at FILL_IN mm:ss), and [analytical queries](https://github.com/LeonardRys3005/Proyecto_Base_de_Datos/blob/v1.0-final/asignado/analiticas) (RANK, LAG and ROW_NUMBER window functions; the borough totals agree with the article's Table 3).
- **Completed extras.** None (no SQL injection lab or data cube report for this project).

### Evidence for Partial 3

| Proposed improvement | Implementation | Screenshot | Verification |
| --- | --- | --- | --- |
| [M1 · Domain constraints (issue)](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/issues/1) | [Commit or pull request](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/commit/b7ca7c73abbb60805320920d38dc73883f05c868) · [`m1-restricciones-dominio.sql`](docs/mejoras/m1-restricciones-dominio.sql) | [Result](docs/img/parcial-3/mejora-01.png) | Before: a fact with consumption −999 and a date with month 13 are accepted. After: both are rejected by `ck_consumo_no_negativo` and `ck_bimestre`; 70,886 facts unchanged. |
| [M2 · Single-grain view (issue)](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/issues/2) | [Commit or pull request](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/commit/b7ca7c73abbb60805320920d38dc73883f05c868) · [`m2-vista-grano-colonia.sql`](docs/mejoras/m2-vista-grano-colonia.sql) | [Result](docs/img/parcial-3/mejora-02.png) | Before: 70,886 rows for 10,641 (date, neighborhood, index) combinations. After: the view has 10,641 rows; the total consumption is identical (120,357,145.33). In bimester 1, 23,266 fact rows cover 1,553 neighborhoods. |
| [M3 · Read-only role (issue)](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/issues/3) | [Commit or pull request](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/commit/b7ca7c73abbb60805320920d38dc73883f05c868) · [`m3-rol-solo-lectura.sql`](docs/mejoras/m3-rol-solo-lectura.sql) | [Result](docs/img/parcial-3/mejora-03.png) | Before: the owner role can `DELETE`. After: `dw_lectura` can `SELECT` (70,886 facts) and gets `permission denied` on `DELETE`, `UPDATE` and `INSERT`. |


## Contributions and credits

| Team member | Contribution | Evidence |
| --- | --- | --- |
| Leonardo Joel Reyes González | One-person team: reading of the article, warehouse survey, relational algebra and normalization (Partial 2), three implemented improvements (Partial 3) | [Commits or pull requests](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/commits/main) |

Credit: the original team of `Data_Warehouse_IJCOPI` and the authors of the manuscript (Hurtado Avilés, Velázquez Arrieta, Pulido Morales, García López, Hernández Martínez and Zagal Flores), the open data sources cited by the article, and the repository's license (MIT). The improvement scripts are original work.

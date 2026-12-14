# Assigned project · CDMX water-consumption data warehouse

<!-- Replace LeonardRys3005, Proyecto_Base_De_Datos and every FILL IN before submitting. -->

Dimensional (star schema) data warehouse of water consumption by neighborhood and climate in Mexico City, from the repository `gabrielhuav/Data_Warehouse_IJCOPI` and the manuscript "Agua · manuscrito v3 con grafo".

## Run and verify

- **Tested environment.** PostgreSQL 16 (warehouse loaded from the repository's `warehouse/` folder), psql or pgAdmin. The improvements need a superuser-level role to create the read-only role. Default port in the repository's Docker setup: 5433.
- **Setup.**
  ```bash
  git clone https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI && cd Data_Warehouse_IJCOPI
  git checkout v1.0-mejoras          # the revision submitted
  # start the warehouse as the repository's README explains (Docker), then:
  cd warehouse/mejoras
  ./ejecutar-mejoras.sh data_warehouse     # works on a COPY of the database; output in salida.txt
  ```
  Each script can also be run alone: `psql -d <db> -v dbname=<db> -v lectura_pass=<password> -f m1-restricciones-dominio.sql` (same for `m2` and `m3`). The password is a placeholder you choose; it is not stored in the repository.
- **Submitted revision.** [Fork at the submitted tag](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/tree/v1.0-mejoras) (upstream revision: FILL_IN commit of `gabrielhuav/Data_Warehouse_IJCOPI` you used).
- **Public demo.** [GitHub Pages](FILL_IN_FORK_PAGES_URL) (static article and site of the repository). Features that need the DBMS (the SQL queries and improvements) are reproduced with the commands above; they do not run on GitHub Pages.

<p>
  <a href="#partial-1"><img alt="See Partial 1" src="https://img.shields.io/badge/Partial%201-6F1D46?style=for-the-badge"></a>
  <a href="#partial-2"><img alt="See Partial 2" src="https://img.shields.io/badge/Partial%202-6F1D46?style=for-the-badge"></a>
  <a href="#partial-3"><img alt="See Partial 3" src="https://img.shields.io/badge/Partial%203-6F1D46?style=for-the-badge"></a>
  <a href="../README.md"><img alt="Back to the portfolio" src="https://img.shields.io/badge/Portfolio-116466?style=for-the-badge"></a>
</p>

## Partial 1

- **Download.** [Original repository](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI) and the [commit or tag you downloaded](FILL_IN_UPSTREAM_REVISION_URL). [Fork](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI).
- **Original reading.** [Original article](FILL_IN_ARTICLE_URL). Title: FILL_IN. Authors: FILL_IN. DOI/source: FILL_IN. APA 7 citation: FILL_IN. Problem: integrate open data on water consumption by neighborhood and on climate into a warehouse to analyze consumption by borough, neighborhood and period. Data: 70,886 consumption facts and 181 climate facts, 1,553 neighborhoods, 4 development indexes, January–June 2019; the borough totals reproduce the article's Table 3 ([comparison](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/asignado/README.md)). Model: star schema (`fact_consumo_agua`, `fact_clima`; dimensions `dim_tiempo`, `dim_ubicacion`, `dim_indice_des`). Result: FILL_IN what the article reports.
- **Reconstructed model.** [Warehouse schema and normal forms](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/normalizacion/almacen-y-formas-normales.md) and [data survey](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/asignado/levantamiento.md).

### Evidence for Partial 1

| Screenshot | What it verifies |
| --- | --- |
| [Original article](docs/img/parcial-1/01-articulo-original.png) | Title, authors, and DOI or publication source |
| [Original repository and revision](docs/img/parcial-1/02-repositorio-revision.png) | Project location and the commit or tag downloaded |
| [Downloaded folder](docs/img/parcial-1/03-carpeta-descargada.png) | Project files on the computer |
| [Source, data, or schema](docs/img/parcial-1/04-fuente-datos-esquema.png) | Where the repository or article shows the data and database |

## Partial 2

- **Updated article.** [Updated manuscript "Agua · manuscrito v3 con grafo"](FILL_IN_MANUSCRIPT_URL), cited in APA 7: FILL_IN. Corresponding code and data revision: FILL_IN. Comparison with the Partial 1 reading (problem, data, method, result): FILL_IN. The current warehouse includes `dim_ubicacion_adyacencia` and the view `v_ubicacion_geom` (neighborhood adjacency, the "graph"); confirm which parts are new compared with your first reading.
- **Local clones.** One screenshot per team member, identified with the GitHub username (one-person team).
- **Relational algebra and SQL.** [Three queries](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/asignado/consultas-asignado.md): question, algebraic expression, operator tree, runnable SQL and results from the database set up locally; checked in RelaX ([group and expressions](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/asignado/relax)).
- **Relational model or normalization.** [Normalization analysis](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/normalizacion/almacen-y-formas-normales.md): `dim_tiempo` is in 2NF with the transitive dependency `mes → bimestre` kept on purpose (it lets queries group by bimester without calculation); `dim_ubicacion` does not satisfy `colonia → alcaldía` because 54 neighborhood names appear in more than one borough, so the key is `id_ubicacion`; fact tables keep their foreign keys (0 orphan facts).
- **Proposed improvements.** [Issues](FILL_IN_ISSUES_URL) (texts ready to paste in [`docs/issues-propuestas.md`](docs/issues-propuestas.md)): each states the limitation, the proposed change and how it will be verified.

### Evidence for Partial 2

| Screenshot | What it verifies |
| --- | --- |
| [Updated article](docs/img/parcial-2/01-articulo-actualizado.png) | Identity and version of the manuscript used |
| [Repository cloned by LeonardRys3005](docs/img/parcial-2/clon-LeonardRys3005.png) | Repository cloned on this team member's own computer |
| [Relational algebra query and result](docs/img/parcial-2/consulta-01.png) | Executed expression and its result (queries 2 and 3: `consulta-02.png`, `consulta-03.png`) |
| [Relational model or normalization](docs/img/parcial-2/modelo-o-normalizacion.png) | Project schema or analysis of the normal forms |

## Partial 3

- **Implementation.** Three improvements built on the Partial 2 proposals ([details and before/after tables](docs/mejoras.md)): M1 domain constraints, M2 single-grain view, M3 read-only role. Scripts: [`docs/mejoras/`](docs/mejoras/) (copy in the fork at `warehouse/mejoras/`, tag `v1.0-mejoras`).
- **Verification.** Same warehouse data before and after each change (70,886 facts). Recorded output: [`salida.txt`](docs/mejoras/salida.txt). Reproduce with `./ejecutar-mejoras.sh data_warehouse`.
- **Final models.** The schema did not change: the improvements add constraints, one view and one role. Editable and exported models: the [normalization analysis](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/normalizacion/almacen-y-formas-normales.md) maps to the implemented schema; the view `v_consumo_colonia_bimestre` is defined in [`m2-vista-grano-colonia.sql`](docs/mejoras/m2-vista-grano-colonia.sql).
- **Demo.** [Submitted revision](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/tree/v1.0-mejoras), [complete project demo on YouTube](FILL_IN_YOUTUBE_URL?t=FILL_IN_SECONDS) (same video as the original project; this demo starts at FILL_IN mm:ss), and [analytical queries](https://github.com/LeonardRys3005/Proyecto_Base_De_Datos/blob/v1.0-final/asignado/analiticas) (RANK, LAG and ROW_NUMBER window functions; the borough totals agree with the article's Table 3).
- **Completed extras.** FILL_IN or "none".

### Evidence for Partial 3

| Proposed improvement | Implementation | Screenshot | Verification |
| --- | --- | --- | --- |
| [M1 · Domain constraints (issue)](FILL_IN_ISSUE_M1_URL) | [Commit or pull request](FILL_IN_COMMIT_M1_URL) · [`m1-restricciones-dominio.sql`](docs/mejoras/m1-restricciones-dominio.sql) | [Result](docs/img/parcial-3/mejora-01.png) | Before: a fact with consumption −999 and a date with month 13 are accepted. After: both are rejected by `ck_consumo_no_negativo` and `ck_bimestre`; 70,886 facts unchanged. |
| [M2 · Single-grain view (issue)](FILL_IN_ISSUE_M2_URL) | [Commit or pull request](FILL_IN_COMMIT_M2_URL) · [`m2-vista-grano-colonia.sql`](docs/mejoras/m2-vista-grano-colonia.sql) | [Result](docs/img/parcial-3/mejora-02.png) | Before: 70,886 rows for 10,641 (date, neighborhood, index) combinations. After: the view has 10,641 rows; the total consumption is identical (120,357,145.33). In bimester 1, 23,266 fact rows cover 1,553 neighborhoods. |
| [M3 · Read-only role (issue)](FILL_IN_ISSUE_M3_URL) | [Commit or pull request](FILL_IN_COMMIT_M3_URL) · [`m3-rol-solo-lectura.sql`](docs/mejoras/m3-rol-solo-lectura.sql) | [Result](docs/img/parcial-3/mejora-03.png) | Before: the owner role can `DELETE`. After: `dw_lectura` can `SELECT` (70,886 facts) and gets `permission denied` on `DELETE`, `UPDATE` and `INSERT`. |

[Automated checks](FILL_IN_CHECKS_URL_OR_REMOVE).

## Contributions and credits

| Team member | Contribution | Evidence |
| --- | --- | --- |
| Leonardo Joel Reyes González | One-person team: reading of the article, warehouse survey, relational algebra and normalization (Partial 2), three implemented improvements (Partial 3) | [Commits or pull requests](https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI/commits/main) |

Credit: the original team of `Data_Warehouse_IJCOPI` and the authors of the manuscript (FILL_IN), the open data sources cited by the article, and the repository's license (FILL_IN). The improvement scripts are original work.

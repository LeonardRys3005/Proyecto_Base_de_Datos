# Ficha · Proyecto asignado · Almacén de consumo de agua de la CDMX

Convención: `{R}` = `https://github.com/USUARIO/REPO/blob/v1.0-final`. Fork del almacén: [COMPLETAR URL del fork y etiqueta o commit].

## 1. Repositorio y lectura del artículo
- Repositorio revisado: `gabrielhuav/Data_Warehouse_IJCOPI` [COMPLETAR commit/etiqueta exacta que clonaste].
- Artículo original: [COMPLETAR título, autores y DOI/fuente].
- **Problema que aborda:** integrar datos abiertos de consumo de agua por colonia y de clima de la CDMX en un almacén dimensional para analizar el consumo por alcaldía, colonia y periodo.
- **Datos:** `fact_consumo_agua` (70,886 filas), `fact_clima` (181), `dim_tiempo` (181 días, enero a junio de 2019), `dim_ubicacion` (1,553 colonias), `dim_indice_des` (4 índices de desarrollo). Los totales por alcaldía de la consulta 2 coinciden con la Tabla 3 del artículo (`{R}/asignado/README.md`).

## 2. Manuscrito actualizado (v3 con grafo)
- Versión citada: Agua · manuscrito v3 con grafo [COMPLETAR cita y fecha/versión del código y datos asociados].
- Qué cambió respecto de la lectura original: [COMPLETAR con lo que viste al comparar; el almacén actual incluye la tabla `dim_ubicacion_adyacencia` y la vista `v_ubicacion_geom` (relación de colonias adyacentes, el «grafo»); confirma contra tu lectura original qué de esto es nuevo].
- Álgebra relacional y normalización: `{R}/asignado/consultas-asignado.md` (3 consultas con pregunta, expresión, árbol, operador principal, SQL y resultado), `{R}/asignado/relax/`, `{R}/normalizacion/almacen-y-formas-normales.md` (formas normales de cada dimensión, dependencias y desnormalización: p. ej. `mes → bimestre` en `dim_tiempo` es una dependencia transitiva conservada por diseño dimensional; `colonia → alcaldía` no se cumple porque 54 nombres de colonia aparecen en más de una alcaldía).

## 3. Mejoras propuestas y su prueba
[COMPLETAR: reconcilia esta tabla con las mejoras que escribiste en el segundo parcial. Si propusiste otras, cámbialas por las tuyas o implementa las tuyas con el mismo formato.]

| # | Limitación | Cambio | Prueba |
|---|---|---|---|
| M1 | El almacén acepta valores imposibles (consumo negativo, mes 13, bimestre 9). | `CHECK` de dominio en `fact_consumo_agua` y `dim_tiempo`. | Insertar un hecho con consumo −999 y una fecha con mes 13: antes se aceptan; después se rechazan; los 70,886 hechos existentes no cambian. |
| M2 | Hay 70,886 filas pero solo 10,641 combinaciones (fecha, colonia, índice): contar filas no cuenta colonias y la restricción `UNIQUE` del grano falla. | Vista `v_consumo_colonia_bimestre` con una fila por combinación (suma de los totales). | Antes/después de `COUNT(*)`; la suma total debe ser idéntica. |
| M3 | Quien consulta usa un rol con permisos de escritura. | Rol `dw_lectura` con solo `SELECT`. | Antes puede borrar; después `DELETE`/`UPDATE`/`INSERT` dan `permission denied` y `SELECT` funciona. |

## 4. Mejoras implementadas y verificadas
Código: `{R}/asignado/mejoras/` (`m1-restricciones-dominio.sql`, `m2-vista-grano-colonia.sql`, `m3-rol-solo-lectura.sql`). Commit/etiqueta: `v1.0-final` [COMPLETAR commit en tu fork del almacén si copias estos scripts allí, p. ej. a `warehouse/mejoras/`].

Cómo se ejecutan (sobre una **copia** de la base; no modifica la original):
```bash
cd asignado/mejoras
./ejecutar-mejoras.sh data_warehouse      # crea data_warehouse_mejoras, aplica M1-M3 y la elimina
```
Para aplicarlas en tu contenedor de Docker: `docker exec -i <contenedor_postgres> psql -U <usuario> -d <base> -v dbname=<base> -v lectura_pass=<contraseña> -f - < m1-restricciones-dominio.sql` (y lo mismo con m2 y m3).

Salida real de la ejecución: `{R}/asignado/mejoras/salida.txt`.

| Mejora | Antes | Después |
|---|---|---|
| M1 | INSERT con consumo −999: **aceptado**; INSERT con mes 13 y bimestre 9: **aceptado** | Ambos: `ERROR … violates check constraint "ck_consumo_no_negativo"` / `"ck_bimestre"`; hechos = 70,886 sin cambio |
| M2 | 70,886 filas; 10,641 combinaciones; suma 120,357,145.33; en el bimestre 1: 23,266 filas de hecho para 1,553 colonias | Vista: **10,641** filas = 10,641 combinaciones; suma **idéntica** 120,357,145.33; hasta 111 renglones colapsados en uno |
| M3 | El propietario puede `DELETE` | `dw_lectura`: `SELECT` devuelve 70,886; `DELETE`, `UPDATE`, `INSERT` → `permission denied` |

Capturas (una por mejora funcionando): `evidencias-capturas/parcial3/` [COMPLETAR: ejecuta los scripts en tu pgAdmin/psql y captura cada salida].

## 5. Capturas del proyecto asignado
- Parcial 1: artículo (título, autores, DOI), repositorio original y su revisión, proyecto descargado, vista de datos/esquema.
- Parcial 2: manuscrito actualizado, clon abierto (pie con el nombre de quien lo hizo), 3 consultas de álgebra con resultados, análisis de normalización.
- Parcial 3: una captura por mejora (M1, M2, M3).

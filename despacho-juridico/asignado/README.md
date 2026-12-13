# Proyecto asignado · Almacén de consumo de agua de la CDMX

Repositorio de trabajo: tu fork de <https://github.com/gabrielhuav/Data_Warehouse_IJCOPI> (el de la versión actual del artículo; su carpeta `warehouse/` es idéntica a la de `Data_Warehouse_static`). **Lo que se puede hacer sin tu máquina ya está hecho y verificado** contra una copia del almacén cargada con ese `warehouse/`; lo que depende de tu fork (capturas, URL, commit) está en `levantamiento.md` marcado como **[COMPLETAR]**.

| Archivo | Qué es |
|---|---|
| `levantamiento.md` | Pasos exactos para levantar el almacén (Docker, pgAdmin). Faltan tus datos reales. |
| `consultas-asignado.md` | Las 3 consultas con álgebra, árbol, SQL y resultado (Práctica 6-8, ej. 2.3). |
| `relax/` | Grupo de RelaX con muestra, expresiones y resultados esperados. |
| `analiticas/` | 3 consultas con funciones de ventana (Práctica 9-12, ej. 3.4) y su salida. |
| `restricciones-propuestas.sql` / `.salida.txt` | Práctica 4, ej. 1.7.3. |
| `integridad-almacen.sql` / `.salida.txt` | Práctica 5, ej. 2.5. |
| `../normalizacion/almacen-y-formas-normales.md` | Práctica 6-8, ej. 1.4. |

## Práctica 4, ej. 1.7.2 · Comparación con el artículo

Los totales por alcaldía de la consulta 2 coinciden con la Tabla 3 del artículo (Cuauhtémoc 18,401,765.79; Miguel Hidalgo 14,490,397.15; Benito Juárez 13,780,118.64; Gustavo A. Madero 13,480,100.57; Álvaro Obregón 9,608,545.20). El almacén trae 70,886 filas de hechos de consumo y 181 de clima. Periodo de los datos: enero a junio de 2019 (181 días en `dim_tiempo`); si tus cifras difieren de las del artículo, revisa que cargaste el mismo recorte.

## Práctica 4, ej. 1.7.3 · Tres restricciones propuestas, probadas en una copia

| # | Restricción | ¿Los datos la cumplen? |
|---|---|---|
| 1 | `CHECK (consumo_total >= 0)` en `fact_consumo_agua` (el agua consumida no es negativa) | **Sí**: se agrega sin error |
| 2 | `CHECK (bimestre BETWEEN 1 AND 6)` y `CHECK (mes BETWEEN 1 AND 12)` en `dim_tiempo` | **Sí** |
| 3 | `UNIQUE (id_tiempo, id_ubicacion, id_indice_des)` en `fact_consumo_agua` (una fila por fecha, colonia e índice) | **No**: `could not create unique index "uq_grano"`. Ver hallazgo abajo. |

## Práctica 5, ej. 2.5 · Integridad referencial del almacén

1. **Tabla de hechos, dimensiones y granularidad.** Hechos: `fact_consumo_agua` (70,886 filas) y `fact_clima` (181). Dimensiones: `dim_tiempo` (181), `dim_ubicacion` (1,553), `dim_indice_des` (4). Una fila de `fact_consumo_agua` es el consumo de agua de una **colonia** para un **índice de desarrollo** en un **bimestre**, con ocho medidas (totales y promedios, domésticos, no domésticos y mixtos).
2. **Claves foráneas declaradas: sí**, las 4 (`consumo → tiempo, ubicacion, indice`; `clima → tiempo`). Consultas de huérfanos: **0** hechos que apunten a dimensiones inexistentes y **0** nulos en las claves foráneas (`integridad-almacen.salida.txt`).
3. **Como ya están declaradas, no hay que agregarlas.** Se aprovechó la copia para probar la propuesta 3 de arriba, que revela un **hallazgo sobre la granularidad**:
   - 70,886 filas pero solo **10,641 combinaciones distintas** de (fecha, colonia, índice): hasta 8 y más filas comparten esa combinación (2,509 combinaciones aparecen una vez, 1,630 dos veces, 1,155 tres…).
   - Los hechos usan solo **3 fechas** (2019-02-28, 2019-04-30, 2019-06-30), una por bimestre: el tiempo se registra al cierre del bimestre.
   - **Interpretación (hipótesis, por confirmar con el artículo o el equipo del repositorio):** dentro de una misma colonia hay varias filas por bimestre porque el dato fuente trae un renglón por manzana o por tipo de uso y el almacén no lo agrega; faltaría una dimensión (manzana/uso) o una agregación previa. Mientras tanto, **sumar** consumo es correcto pero **contar filas** no cuenta colonias.
   - **Por qué un almacén omite claves foráneas a propósito:** acelera las cargas masivas (no valida cada fila) y los datos ya vienen limpios de un proceso ETL controlado. **Riesgo:** si el ETL falla, entran hechos huérfanos que las consultas con reunión interna descartan **en silencio**, y el total cambia sin avisar. Este almacén sí las declara; la verificación de huérfanos en 0 muestra que las cumple.

## Práctica 9-12, ej. 3.4 · Tres consultas analíticas con funciones de ventana

Archivos y salida completa en `analiticas/`.

| Consulta | Ventana | Hallazgo (resultados reales) |
|---|---|---|
| `a1` ranking de alcaldías por bimestre | `RANK() OVER (PARTITION BY bimestre ORDER BY consumo DESC)` | En el bimestre 1: Cuauhtémoc 5,809,982.26 (1.º), Miguel Hidalgo 4,468,830.27 (2.º), Benito Juárez 4,416,820.03 (3.º) |
| `a2` variación bimestral por alcaldía | `LAG(consumo) OVER (PARTITION BY alcaldia ORDER BY bimestre)` | Álvaro Obregón: +15.5 % del bimestre 1 al 2 y −2.5 % al 3; Benito Juárez es la más estable (+5.2 %, +1.6 %) |
| `a3` 3 colonias de mayor consumo en las 3 alcaldías de mayor consumo | `ROW_NUMBER()` y `SUM() OVER (PARTITION BY alcaldia)` para el porcentaje | Cuauhtémoc: Juárez 5.7 %, Centro IV 4.6 %, Doctores IV 4.1 % de su alcaldía; ninguna colonia concentra más del 6 %: el consumo está repartido |

El consumo por alcaldía de a1 suma, para Cuauhtémoc, 18.4 millones en los tres bimestres, igual que la consulta 2.

## Práctica 6-8 · Ej. 2.3 y exposición

El álgebra y los árboles de 3 consultas están en `consultas-asignado.md`. El operador que hace el trabajo pesado: en la consulta 1, la **selección** (filtra 1,553 colonias a 59); en la 2, la **reunión** de 70,886 hechos con las ubicaciones, seguida de la **agrupación**; en la 3, las **dos agrupaciones** sobre hechos distintos y la reunión final de dos relaciones pequeñas (3 filas cada una).

# Improvements to the warehouse: proposal, implementation and before/after

(Texto en español.)

## Proposals (Partial 2) 

[COMPLETAR: reconcilia esta tabla con las mejoras que escribiste en el segundo parcial. Si propusiste otras, cámbialas por las tuyas o implementa las tuyas con el mismo formato.]

| # | Limitación | Cambio | Prueba |
|---|---|---|---|
| M1 | El almacén acepta valores imposibles (consumo negativo, mes 13, bimestre 9). | `CHECK` de dominio en `fact_consumo_agua` y `dim_tiempo`. | Insertar un hecho con consumo −999 y una fecha con mes 13: antes se aceptan; después se rechazan; los 70,886 hechos existentes no cambian. |
| M2 | Hay 70,886 filas pero solo 10,641 combinaciones (fecha, colonia, índice): contar filas no cuenta colonias y la restricción `UNIQUE` del grano falla. | Vista `v_consumo_colonia_bimestre` con una fila por combinación (suma de los totales). | Antes/después de `COUNT(*)`; la suma total debe ser idéntica. |
| M3 | Quien consulta usa un rol con permisos de escritura. | Rol `dw_lectura` con solo `SELECT`. | Antes puede borrar; después `DELETE`/`UPDATE`/`INSERT` dan `permission denied` y `SELECT` funciona. |

## 4. Mejoras implementadas y verificadas
Código: `docs/mejoras/` (`m1-restricciones-dominio.sql`, `m2-vista-grano-colonia.sql`, `m3-rol-solo-lectura.sql`). Commit/etiqueta: `v1.0-final` [COMPLETAR commit en tu fork del almacén si copias estos scripts allí, p. ej. a `warehouse/mejoras/`].

Cómo se ejecutan (sobre una **copia** de la base; no modifica la original):
```bash
cd asignado/mejoras
./ejecutar-mejoras.sh data_warehouse      # crea data_warehouse_mejoras, aplica M1-M3 y la elimina
```
Para aplicarlas en tu contenedor de Docker: `docker exec -i <contenedor_postgres> psql -U <usuario> -d <base> -v dbname=<base> -v lectura_pass=<contraseña> -f - < m1-restricciones-dominio.sql` (y lo mismo con m2 y m3).

Salida real de la ejecución: `docs/mejoras/salida.txt`.

| Mejora | Antes | Después |
|---|---|---|
| M1 | INSERT con consumo −999: **aceptado**; INSERT con mes 13 y bimestre 9: **aceptado** | Ambos: `ERROR … violates check constraint "ck_consumo_no_negativo"` / `"ck_bimestre"`; hechos = 70,886 sin cambio |
| M2 | 70,886 filas; 10,641 combinaciones; suma 120,357,145.33; en el bimestre 1: 23,266 filas de hecho para 1,553 colonias | Vista: **10,641** filas = 10,641 combinaciones; suma **idéntica** 120,357,145.33; hasta 111 renglones colapsados en uno |
| M3 | El propietario puede `DELETE` | `dw_lectura`: `SELECT` devuelve 70,886; `DELETE`, `UPDATE`, `INSERT` → `permission denied` |

Capturas (una por mejora funcionando): `evidencias-capturas/parcial3/` [COMPLETAR: ejecuta los scripts en tu pgAdmin/psql y captura cada salida].


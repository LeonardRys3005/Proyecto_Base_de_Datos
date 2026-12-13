# Práctica 4 · Ejercicio 1.3 · Fuente de datos del proyecto propio

## Conclusión: los datos son SINTÉTICOS

El dominio (expedientes de un despacho de litigio civil y familiar) maneja datos personales y secreto profesional. No existe un conjunto abierto a nivel expediente. Los datos de este repositorio **son sintéticos**, generados con `db/seed/generar_datos.py` (semilla fija: mismos archivos siempre). Ningún nombre, CURP, RFC, teléfono o expediente corresponde a una persona o caso real.

## Dónde se buscó y qué se encontró

| Dónde | Términos | Resultado |
|---|---|---|
| Poder Judicial de la CDMX, sección *Estadística* | «datos abiertos», «juzgados civiles familiares», «expedientes», «audiencias» | Publica **informes y anuarios estadísticos en PDF con cifras agregadas** (asuntos ingresados, concluidos, por materia y juzgado), no registros por expediente. Ejemplos: [Anuario Estadístico 2024](https://www.poderjudicialcdmx.gob.mx/wp-content/uploads/ANUARIO-2024.pdf), [Informe Estadístico mayo 2026](https://poderjudicialcdmx.gob.mx/estadistica/wp-content/uploads/Informe-Estadistico_Mayo-2026.pdf). |
| Portal de datos abiertos de la CDMX (búsqueda web) | «Poder Judicial CDMX», «estadística judicial», «juzgados» | No apareció un conjunto con expedientes, partes, actuaciones, términos o audiencias. |
| INEGI (catálogo de microdatos) | «justicia», «juzgados» | Encuestas y censos de impartición de justicia agregados por entidad; sin nivel expediente. |

> **Antes de entregar:** repite una de estas búsquedas tú mismo y anota la fecha. La práctica exige que quien entrega justifique dónde buscó. Si encuentras un conjunto real, este documento y el cargador cambian.

Además, aunque existieran, los expedientes familiares incluyen datos de menores y de violencia familiar; publicarlos sin anonimizar sería ilegal, y anonimizarlos destruiría justo la estructura (quién interviene, quién atiende) que el modelo necesita.

## Cómo se generan los datos para que sean útiles

- Respetan **todas** las restricciones del esquema (CHECK, UNIQUE y claves foráneas): si no lo hicieran, la carga se revierte.
- Tamaños: 260 asuntos, 400 partes, 1,623 actuaciones, 818 términos, 397 audiencias, 554 intervenciones, 518 participaciones (≥ 200 en cada tabla principal); 24 juzgados, 40 abogados y 4 roles en los catálogos.
- Variación intencional para que las consultas devuelvan algo interesante: 10 % de partes sin domicilio, 10 % de juicios civiles sin monto, estados repartidos (55 % activo, 25 % concluido, 10 % suspendido, 10 % archivado), términos vencidos y por vencer, audiencias pasadas (con resultado) y futuras (sin él).
- Un caso diseñado para la **división**: el Juzgado 12.º Civil tiene solo 5 asuntos; un abogado participa en los 5 y otro en 4 de 5.
- Fecha de corte de los datos: **11 de diciembre de 2026**.

## Tabla de correspondencia

No hay conjunto de origen, así que cada CSV corresponde 1 a 1 con su tabla (`db/seed/datos/<tabla>.csv` → `<tabla>`, columnas en el mismo orden que el encabezado). No hay campos sin usar.

## Qué «venía mal»

En un conjunto sintético no hay duplicados ni acentos rotos de origen. Los problemas reales de calidad que el generador **simula a propósito** son los valores ausentes (domicilio, monto, especialidad, descripción) y los términos sin cumplir. Se decidió conservarlos como NULL (no inventar valores) y que las consultas los traten explícitamente (`IS NULL`, `COUNT(columna)`).

## Reproducir

```bash
python3 db/seed/generar_datos.py   # regenera los CSV (idénticos)
./db/poblar/poblar.sh              # los carga con \copy como despacho_app, repetible y todo o nada
```

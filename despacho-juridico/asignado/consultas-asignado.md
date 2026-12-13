# Consultas del proyecto asignado: consumo de agua en la CDMX

Base: `data_warehouse` (PostgreSQL 16, contenedor `data_warehouse_cdmx`, puerto 5433).
Tablas usadas: `fact_consumo_agua`, `fact_clima`, `dim_ubicacion`, `dim_tiempo`.

Notación: σ selección, π proyección, ⋈ reunión natural, γ agrupación con funciones agregadas, ← asignación.
`ORDER BY` y `LIMIT` solo acomodan la salida y no forman parte del álgebra básica.

> Los resultados de abajo son los que devolvió mi base de pruebas.
> **Pega aquí los tuyos** (captura de pgAdmin o de `psql`) y comprueba que coinciden.

---

## Consulta 1. Selección y proyección

**Pregunta:** ¿Qué colonias tiene la alcaldía Cuauhtémoc y dónde están?

**Álgebra relacional**

```
π colonia, latitud, longitud ( σ alcaldia = 'CUAUHTEMOC' ( dim_ubicacion ) )
```

**Árbol de operadores**

```
π colonia, latitud, longitud
└── σ alcaldia = 'CUAUHTEMOC'        <- operador principal: reduce 1,553 filas a 59
    └── dim_ubicacion (1,553 filas)
```

**SQL equivalente**

```sql
SELECT colonia, latitud, longitud
FROM dim_ubicacion
WHERE alcaldia = 'CUAUHTEMOC'
ORDER BY colonia;
```

**Cómo corresponde:** `WHERE` es la selección σ y la lista del `SELECT` es la proyección π.

**Resultado:** 59 filas. Las primeras cinco:

| colonia | latitud | longitud |
| --- | --- | --- |
| ALGARIN | 19.405741 | -99.140781 |
| ASTURIAS | 19.404617 | -99.130277 |
| ASTURIAS (AMPL) | 19.406975 | -99.130911 |
| ATLAMPA | 19.457972 | -99.156815 |
| BUENAVISTA I | 19.449311 | -99.148165 |

**Mi captura:** *[pegar]*

---

## Consulta 2. Reunión y agrupación

**Pregunta:** ¿Qué alcaldías concentran el mayor volumen de consumo facturado?

**Álgebra relacional**

```
γ alcaldia; SUM(consumo_total) → total ( fact_consumo_agua ⋈ dim_ubicacion )
```

La reunión natural se hace por `id_ubicacion`, el único atributo que tienen en común las dos tablas.

**Árbol de operadores**

```
γ alcaldia; SUM(consumo_total) → total      <- operador principal (raíz)
└── ⋈ id_ubicacion                           <- hace el trabajo pesado
    ├── fact_consumo_agua (70,886 filas)
    └── dim_ubicacion (1,553 filas)
```

**SQL equivalente**

```sql
SELECT u.alcaldia, SUM(f.consumo_total) AS total
FROM fact_consumo_agua f
JOIN dim_ubicacion u USING (id_ubicacion)
GROUP BY u.alcaldia
ORDER BY total DESC
LIMIT 5;
```

**Cómo corresponde:** `JOIN ... USING` es la reunión ⋈, y `GROUP BY` con `SUM` es la agrupación γ.

**Resultado:** las cinco alcaldías con mayor volumen (m³):

| alcaldia | total |
| --- | --- |
| CUAUHTEMOC | 18,401,765.79 |
| MIGUEL HIDALGO | 14,490,397.15 |
| BENITO JUAREZ | 13,780,118.64 |
| GUSTAVO A. MADERO | 13,480,100.57 |
| ALVARO OBREGON | 9,608,545.20 |

**Comprobación:** coincide con la Tabla 3 del manuscrito (Cuauhtémoc, 18,401,765.79 m³).

**Mi captura:** *[pegar]*

---

## Consulta 3. Reunión de dos agregaciones

**Pregunta:** ¿Cómo cambian el consumo de agua y el clima de un bimestre a otro?

**Álgebra relacional, por pasos**

```
A ← γ anio, bimestre; SUM(consumo_total) → total_agua
      ( fact_consumo_agua ⋈ dim_tiempo )

C ← γ anio, bimestre; AVG(temp_promedio) → temp_prom, SUM(lluvia_total) → lluvia
      ( fact_clima ⋈ dim_tiempo )

R ← A ⋈ C
```

**Árbol de operadores**

```
⋈ anio, bimestre                              <- operador principal (raíz): une A y C
├── γ → total_agua                            <- el trabajo pesado está aquí
│   └── ⋈ id_tiempo
│       ├── fact_consumo_agua (70,886 filas)
│       └── dim_tiempo (181 filas)
└── γ → temp_prom, lluvia
    └── ⋈ id_tiempo
        ├── fact_clima (181 filas)
        └── dim_tiempo (181 filas)
```

**SQL equivalente**

```sql
WITH a AS (
  SELECT t.anio, t.bimestre,
         SUM(f.consumo_total) AS total_agua
  FROM fact_consumo_agua f
  JOIN dim_tiempo t USING (id_tiempo)
  GROUP BY t.anio, t.bimestre
),
c AS (
  SELECT t.anio, t.bimestre,
         ROUND(AVG(k.temp_promedio), 2) AS temp_prom,
         SUM(k.lluvia_total) AS lluvia
  FROM fact_clima k
  JOIN dim_tiempo t USING (id_tiempo)
  GROUP BY t.anio, t.bimestre
)
SELECT *
FROM a NATURAL JOIN c
ORDER BY bimestre;
```

**Cómo corresponde:** cada bloque `WITH` es una asignación del álgebra (`a` es A y `c` es C), y `NATURAL JOIN` es la reunión final A ⋈ C sobre `anio` y `bimestre`.

**Resultado:**

| anio | bimestre | total_agua (m³) | temp_prom (°C) | lluvia (mm) |
| --- | --- | --- | --- | --- |
| 2019 | 1 | 37,663,466.692 | 15.50 | 13.50 |
| 2019 | 2 | 41,519,580.96 | 18.88 | 45.00 |
| 2019 | 3 | 41,174,097.68 | 19.46 | 186.60 |

**Lectura:** el bimestre 2 factura más y el 3 es el más lluvioso. Son solo tres puntos de un semestre, así que no permiten hablar de causa. El manuscrito lo advierte.

**Mi captura:** *[pegar]*

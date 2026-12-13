-- Práctica 5 ej. 2.5: integridad referencial del almacén.
\echo '== Granularidad: tabla de hechos, dimensiones y cuántas filas hay'
SELECT 'fact_consumo_agua' AS tabla, count(*) FROM fact_consumo_agua UNION ALL SELECT 'fact_clima', count(*) FROM fact_clima
UNION ALL SELECT 'dim_tiempo', count(*) FROM dim_tiempo UNION ALL SELECT 'dim_ubicacion', count(*) FROM dim_ubicacion
UNION ALL SELECT 'dim_indice_des', count(*) FROM dim_indice_des;
\echo '== Claves foráneas declaradas en el esquema'
SELECT conrelid::regclass AS hechos, conname, confrelid::regclass AS dimension FROM pg_constraint WHERE contype = 'f' ORDER BY 1, 2;
\echo '== Hechos que apuntan a dimensiones inexistentes (todo debe ser 0)'
SELECT 'consumo -> tiempo' AS comprobacion, count(*) FROM fact_consumo_agua f WHERE NOT EXISTS (SELECT 1 FROM dim_tiempo t WHERE t.id_tiempo = f.id_tiempo)
UNION ALL SELECT 'consumo -> ubicacion', count(*) FROM fact_consumo_agua f WHERE NOT EXISTS (SELECT 1 FROM dim_ubicacion u WHERE u.id_ubicacion = f.id_ubicacion)
UNION ALL SELECT 'consumo -> indice', count(*) FROM fact_consumo_agua f WHERE NOT EXISTS (SELECT 1 FROM dim_indice_des d WHERE d.id_indice_des = f.id_indice_des)
UNION ALL SELECT 'clima -> tiempo', count(*) FROM fact_clima f WHERE NOT EXISTS (SELECT 1 FROM dim_tiempo t WHERE t.id_tiempo = f.id_tiempo);
\echo '== Nulos en las claves foráneas de los hechos (todo debe ser 0)'
SELECT count(*) FILTER (WHERE id_tiempo IS NULL) AS tiempo_nulo, count(*) FILTER (WHERE id_ubicacion IS NULL) AS ubicacion_nula,
       count(*) FILTER (WHERE id_indice_des IS NULL) AS indice_nulo FROM fact_consumo_agua;
\echo '== Hallazgo sobre la granularidad: (fecha, colonia, índice) NO identifica un renglón de hechos'
SELECT count(*) AS filas, count(DISTINCT (id_tiempo, id_ubicacion, id_indice_des)) AS combinaciones_distintas FROM fact_consumo_agua;
SELECT veces_repetida, count(*) AS combinaciones FROM (SELECT count(*) AS veces_repetida FROM fact_consumo_agua GROUP BY id_tiempo, id_ubicacion, id_indice_des) x GROUP BY 1 ORDER BY 1 LIMIT 5;
\echo '== Las fechas de los hechos son solo 3 (una por bimestre): el tiempo se registra al cierre del bimestre'
SELECT t.fecha, t.bimestre, count(*) AS filas FROM fact_consumo_agua f JOIN dim_tiempo t USING (id_tiempo) GROUP BY 1, 2 ORDER BY 1;

# Parte 3.1 · Consultas SQL sobre el despacho

Todas se ejecutan con `psql -f consultas/NN-nombre.sql` sobre la base poblada. Los resultados de este archivo se regeneran con `python3 tests/generar_consultas_md.py`. La fecha de corte de los datos es el **11 de diciembre de 2026** y está escrita en las consultas (no se usa `CURRENT_DATE`) para que los resultados sean reproducibles.

Los resultados de 14 de ellas se recalculan además con Python sobre los CSV (`tests/verificar_consultas.py`) y deben coincidir.

## 01. Proyección con DISTINCT

**Pregunta.** ¿Qué especialidades distintas tienen los abogados del despacho?

```sql
SELECT DISTINCT especialidad
  FROM abogado
 WHERE especialidad IS NOT NULL
 ORDER BY especialidad;
```

**Resultado:** 4 rows.

```text
especialidad
Derecho civil
Derecho familiar
Derecho mercantil
Derecho procesal
```

**Por qué es correcta.** DISTINCT elimina repetidos y la condición IS NOT NULL descarta a quienes no declararon especialidad; hay 4 valores posibles en el generador.

## 02. ORDER BY de varias columnas

**Pregunta.** ¿Cuáles son los 10 asuntos activos iniciados más recientemente (desempate por expediente)?

```sql
SELECT num_expediente, id_juzgado, fecha_inicio
  FROM asunto
 WHERE estado = 'activo'
 ORDER BY fecha_inicio DESC, num_expediente
 LIMIT 10;
```

**Resultado:** 10 rows.

```text
num_expediente | id_juzgado | fecha_inicio
392/2026 | 20 | 2026-11-16
426/2026 | 23 | 2026-11-15
480/2026 | 9 | 2026-11-06
506/2026 | 4 | 2026-10-22
615/2026 | 18 | 2026-10-22
964/2026 | 7 | 2026-09-30
...
```

**Por qué es correcta.** Se ordena por fecha descendente y luego por expediente; LIMIT 10 recorta después de ordenar.

## 03. Patrones con LIKE

**Pregunta.** ¿Qué partes físicas llevan el apellido García?

```sql
SELECT id_parte, nombre_razon_social
  FROM parte
 WHERE tipo_persona = 'fisica'
   AND nombre_razon_social LIKE '%García%'
 ORDER BY nombre_razon_social;
```

**Resultado:** 10 rows.

```text
id_parte | nombre_razon_social
160 | Alejandro García Reyes
101 | Daniela Gómez García
152 | Gabriela Morales García
151 | Héctor Mendoza García
88 | Javier Cruz García
52 | Miguel Díaz García
...
```

**Por qué es correcta.** El patrón '%García%' reconoce el apellido en cualquier posición; se restringe a personas físicas para no traer razones sociales.

## 04. Rango con BETWEEN

**Pregunta.** ¿Qué asuntos civiles se iniciaron durante 2025?

```sql
SELECT id_asunto, num_expediente, fecha_inicio
  FROM asunto
 WHERE materia = 'civil'
   AND fecha_inicio BETWEEN DATE '2025-01-01' AND DATE '2025-12-31'
 ORDER BY fecha_inicio;
```

**Resultado:** 42 rows.

```text
id_asunto | num_expediente | fecha_inicio
150 | 794/2025 | 2025-01-04
88 | 632/2025 | 2025-01-17
23 | 799/2025 | 2025-02-09
7 | 700/2025 | 2025-02-09
69 | 478/2025 | 2025-02-28
74 | 701/2025 | 2025-03-13
...
```

**Por qué es correcta.** BETWEEN incluye ambos extremos: del 1 de enero al 31 de diciembre de 2025. Se verificó contando con Python sobre el CSV.

## 05. Lista con IN

**Pregunta.** ¿Qué asuntos familiares están suspendidos o archivados?

```sql
SELECT id_asunto, num_expediente, estado
  FROM asunto
 WHERE materia = 'familiar'
   AND estado IN ('suspendido', 'archivado')
 ORDER BY estado, id_asunto;
```

**Resultado:** 24 rows.

```text
id_asunto | num_expediente | estado
159 | 730/2024 | archivado
165 | 130/2026 | archivado
166 | 962/2024 | archivado
194 | 119/2026 | archivado
199 | 714/2026 | archivado
202 | 432/2025 | archivado
...
```

**Por qué es correcta.** IN equivale a dos igualdades con OR; el resultado contiene solo asuntos de materia familiar en esos dos estados.

## 06. Valores nulos

**Pregunta.** ¿Qué partes no tienen domicilio registrado?

```sql
SELECT id_parte, tipo_persona, nombre_razon_social
  FROM parte
 WHERE calle_numero IS NULL
 ORDER BY id_parte;
```

**Resultado:** 31 rows.

```text
id_parte | tipo_persona | nombre_razon_social
9 | fisica | Sofía Salazar Salazar
13 | fisica | Iván Salazar Salazar
20 | fisica | Mónica Reyes Gómez
56 | fisica | Héctor Mendoza Ruiz
67 | fisica | Ricardo Rodríguez Castillo
90 | fisica | Mónica López Álvarez
...
```

**Por qué es correcta.** Con NULL no sirve '= NULL' (daría desconocido); se usa IS NULL. El generador dejó 10 % de las partes sin domicilio.

## 07. Combinación de condiciones

**Pregunta.** ¿Qué asuntos son civiles con monto mayor a un millón, o familiares activos con menores?

```sql
SELECT a.id_asunto, a.materia, a.estado, jc.monto_reclamado, jf.hay_menores
  FROM asunto a
  LEFT JOIN juicio_civil    jc ON jc.id_asunto = a.id_asunto
  LEFT JOIN juicio_familiar jf ON jf.id_asunto = a.id_asunto
 WHERE (jc.monto_reclamado > 1000000)
    OR (jf.hay_menores AND a.estado = 'activo')
 ORDER BY a.materia, a.id_asunto;
```

**Resultado:** 57 rows.

```text
id_asunto | materia | estado | monto_reclamado | hay_menores
39 | civil | activo | 1378007.00 | 
51 | civil | activo | 1911685.02 | 
76 | civil | activo | 1099768.20 | 
107 | civil | concluido | 1081030.62 | 
128 | civil | activo | 1656072.68 | 
143 | civil | activo | 1542778.59 | 
...
```

**Por qué es correcta.** Los paréntesis fijan la precedencia: cada rama exige su propia pareja de condiciones. Los LEFT JOIN conservan el asunto aunque no tenga fila en el otro subtipo.

## 08. Funciones agregadas

**Pregunta.** ¿Cuántos juicios civiles hay y cuáles son el monto mínimo, máximo, promedio y total reclamado?

```sql
SELECT COUNT(*)               AS juicios,
       COUNT(monto_reclamado) AS con_monto,
       MIN(monto_reclamado)   AS minimo,
       MAX(monto_reclamado)   AS maximo,
       ROUND(AVG(monto_reclamado), 2) AS promedio,
       SUM(monto_reclamado)   AS total
  FROM juicio_civil;
```

**Resultado:** 1 row.

```text
juicios | con_monto | minimo | maximo | promedio | total
150 | 134 | 11946.11 | 1911685.02 | 314708.55 | 42170945.49
```

**Por qué es correcta.** COUNT(*) cuenta los 150 juicios; COUNT(monto_reclamado) y las demás agregadas ignoran los NULL, por eso las dos cuentas difieren.

## 09. COUNT(DISTINCT)

**Pregunta.** ¿Cuántos abogados distintos y cuántos asuntos distintos aparecen en la tabla de audiencias?

```sql
SELECT COUNT(*)                AS audiencias,
       COUNT(DISTINCT cedula)    AS abogados,
       COUNT(DISTINCT id_asunto) AS asuntos
  FROM audiencia;
```

**Resultado:** 1 row.

```text
audiencias | abogados | asuntos
397 | 40 | 219
```

**Por qué es correcta.** Sin DISTINCT se contarían las 397 audiencias; con DISTINCT se cuenta cada abogado y cada asunto una vez.

## 10. GROUP BY de dos columnas

**Pregunta.** ¿Cuántos asuntos hay por materia y por estado?

```sql
SELECT materia, estado, COUNT(*) AS n
  FROM asunto
 GROUP BY materia, estado
 ORDER BY materia, estado;
```

**Resultado:** 8 rows.

```text
materia | estado | n
civil | activo | 78
civil | archivado | 17
civil | concluido | 43
civil | suspendido | 12
familiar | activo | 67
familiar | archivado | 11
...
```

**Por qué es correcta.** La suma de la columna n debe dar 260, el total de asuntos: cada asunto cae en exactamente un grupo.

## 11. HAVING sobre un agregado

**Pregunta.** ¿Qué abogados participan en 15 asuntos o más?

```sql
SELECT ab.cedula, ab.nombre, COUNT(DISTINCT p.id_asunto) AS asuntos
  FROM abogado ab
  JOIN participacion p ON p.cedula = ab.cedula
 GROUP BY ab.cedula, ab.nombre
HAVING COUNT(DISTINCT p.id_asunto) >= 15
 ORDER BY asuntos DESC, ab.nombre;
```

**Resultado:** 13 rows.

```text
cedula | nombre | asuntos
9743065 | Óscar Hernández Morales | 21
2037559 | Elena Salazar Torres | 19
9810505 | José Díaz Álvarez | 19
4050000 | Ana Chávez Robles | 18
2407934 | Héctor Álvarez Torres | 18
2698364 | Jorge Salazar Cruz | 18
...
```

**Por qué es correcta.** HAVING filtra grupos ya agregados (WHERE no puede, porque el conteo no existe aún). Se cuenta DISTINCT id_asunto porque un abogado puede tener dos roles en un asunto.

## 12. GROUP BY con JOIN y HAVING

**Pregunta.** ¿Qué juzgados con al menos 10 asuntos tienen más actuaciones por asunto en promedio?

```sql
SELECT j.nombre, COUNT(*) AS asuntos, ROUND(AVG(a.total_actuaciones), 2) AS actuaciones_promedio
  FROM asunto a
  JOIN juzgado j ON j.id_juzgado = a.id_juzgado
 GROUP BY j.id_juzgado, j.nombre
HAVING COUNT(*) >= 10
 ORDER BY actuaciones_promedio DESC, j.nombre;
```

**Resultado:** 15 rows.

```text
nombre | asuntos | actuaciones_promedio
Juzgado 5.º Familiar | 11 | 7.45
Juzgado 11.º Civil | 16 | 7.06
Juzgado 1.º Civil | 10 | 6.80
Juzgado 9.º Civil | 12 | 6.67
Juzgado 3.º Civil | 13 | 6.54
Juzgado 6.º Civil | 11 | 6.27
...
```

**Por qué es correcta.** Se agrupa por juzgado, se descartan los de menos de 10 asuntos y se ordena por el promedio del dato derivado total_actuaciones.

## 13. Reunión interna

**Pregunta.** ¿En qué juzgado y alcaldía se tramita cada uno de los 15 asuntos más antiguos?

```sql
SELECT a.num_expediente, a.fecha_inicio, j.nombre AS juzgado, j.alcaldia
  FROM asunto a
  JOIN juzgado j ON j.id_juzgado = a.id_juzgado
 ORDER BY a.fecha_inicio, a.id_asunto
 LIMIT 15;
```

**Resultado:** 15 rows.

```text
num_expediente | fecha_inicio | juzgado | alcaldia
704/2023 | 2023-01-15 | Juzgado 8.º Civil | Iztapalapa
546/2023 | 2023-01-23 | Juzgado 3.º Civil | La Magdalena Contreras
811/2023 | 2023-01-23 | Juzgado 5.º Familiar | Miguel Hidalgo
267/2023 | 2023-01-28 | Juzgado 9.º Familiar | Venustiano Carranza
570/2023 | 2023-01-29 | Juzgado 12.º Familiar | Tlalpan
199/2023 | 2023-02-14 | Juzgado 12.º Familiar | Tlalpan
...
```

**Por qué es correcta.** INNER JOIN por la clave foránea; como id_juzgado es NOT NULL, ningún asunto se pierde en la reunión.

## 14. Reunión de más de tres tablas

**Pregunta.** ¿Cuál es la agenda de audiencias del 14 al 18 de diciembre de 2026, con juzgado, abogado y rol?

```sql
SELECT au.fecha, au.hora, au.sala, j.nombre AS juzgado, a.num_expediente,
       ab.nombre AS abogado, r.nombre_rol AS rol
  FROM audiencia au
  JOIN asunto  a  ON a.id_asunto = au.id_asunto
  JOIN juzgado j  ON j.id_juzgado = a.id_juzgado
  JOIN abogado ab ON ab.cedula = au.cedula
  JOIN rol     r  ON r.id_rol = au.id_rol
 WHERE au.fecha BETWEEN DATE '2026-12-14' AND DATE '2026-12-18'
 ORDER BY au.fecha, au.hora;
```

**Resultado:** 5 rows.

```text
fecha | hora | sala | juzgado | num_expediente | abogado | rol
2026-12-14 | 09:00:00 | Sala C | Juzgado 3.º Civil | 344/2026 | Ana Aguilar Castillo | Apoyo
2026-12-14 | 16:30:00 | Sala B | Juzgado 6.º Civil | 771/2026 | Verónica Robles Pérez | Responsable
2026-12-14 | 16:30:00 | Sala F | Juzgado 7.º Familiar | 398/2024 | Miguel Ortega Álvarez | Pasante
2026-12-14 | 16:30:00 | Sala C | Juzgado 8.º Familiar | 392/2026 | Fernando Jiménez Rodríguez | Responsable
2026-12-16 | 10:00:00 | Sala C | Juzgado 7.º Civil | 964/2026 | Ricardo Vega Medina | Responsable
```

**Por qué es correcta.** Cinco tablas encadenadas por sus claves; cada audiencia tiene exactamente un asunto, un abogado y un rol, por lo que no hay duplicados.

## 15. Reunión externa izquierda

**Pregunta.** ¿Qué asuntos activos no tienen ninguna audiencia programada?

```sql
SELECT a.id_asunto, a.num_expediente, a.fecha_inicio
  FROM asunto a
  LEFT JOIN audiencia au ON au.id_asunto = a.id_asunto
 WHERE a.estado = 'activo'
   AND au.id_audiencia IS NULL
 ORDER BY a.id_asunto;
```

**Resultado:** 17 rows.

```text
id_asunto | num_expediente | fecha_inicio
7 | 700/2025 | 2025-02-09
27 | 448/2025 | 2025-09-13
55 | 629/2026 | 2026-01-26
62 | 773/2024 | 2024-05-23
98 | 179/2025 | 2025-06-24
106 | 729/2025 | 2025-06-01
...
```

**Por qué es correcta.** El LEFT JOIN conserva todos los asuntos activos; los que no encuentran audiencia quedan con NULL, y ese NULL se filtra.

## 16. Reunión externa derecha

**Pregunta.** ¿Cuántos asuntos activos tiene cada juzgado, incluyendo los que tienen cero?

```sql
SELECT j.nombre, COUNT(a.id_asunto) AS activos
  FROM asunto a
 RIGHT JOIN juzgado j ON j.id_juzgado = a.id_juzgado AND a.estado = 'activo'
 GROUP BY j.id_juzgado, j.nombre
 ORDER BY activos, j.nombre;
```

**Resultado:** 24 rows.

```text
nombre | activos
Juzgado 7.º Familiar | 2
Juzgado 12.º Civil | 3
Juzgado 6.º Familiar | 3
Juzgado 8.º Civil | 3
Juzgado 3.º Familiar | 4
Juzgado 8.º Familiar | 4
...
```

**Por qué es correcta.** La condición estado='activo' va en el ON y no en el WHERE: si estuviera en el WHERE descartaría a los juzgados con cero asuntos activos.

## 17. Reunión de una tabla consigo misma

**Pregunta.** ¿Qué pares de abogados han coincidido en 3 asuntos o más?

```sql
SELECT a1.nombre AS abogado_1, a2.nombre AS abogado_2, COUNT(DISTINCT p1.id_asunto) AS asuntos_juntos
  FROM participacion p1
  JOIN participacion p2 ON p2.id_asunto = p1.id_asunto AND p1.cedula < p2.cedula
  JOIN abogado a1 ON a1.cedula = p1.cedula
  JOIN abogado a2 ON a2.cedula = p2.cedula
 GROUP BY a1.nombre, a2.nombre, p1.cedula, p2.cedula
HAVING COUNT(DISTINCT p1.id_asunto) >= 3
 ORDER BY asuntos_juntos DESC, abogado_1, abogado_2;
```

**Resultado:** 9 rows.

```text
abogado_1 | abogado_2 | asuntos_juntos
Jorge Salazar Cruz | Óscar Hernández Morales | 5
Elena Salazar Torres | José Díaz Álvarez | 4
Arturo Gutiérrez Díaz | Mónica Salas Cruz | 3
Fernando Jiménez Rodríguez | José Díaz Álvarez | 3
Fernando Jiménez Rodríguez | Laura López Sánchez | 3
Héctor Álvarez Torres | José Díaz Álvarez | 3
...
```

**Por qué es correcta.** participacion se une consigo misma por asunto; p1.cedula < p2.cedula evita el par repetido (A,B)/(B,A) y el par de uno consigo mismo.

## 18. UNION

**Pregunta.** ¿Qué expedientes requieren atención del 14 al 18 de diciembre de 2026, ya sea por una audiencia o por un término que vence?

```sql
SELECT a.num_expediente, a.id_juzgado
  FROM asunto a JOIN audiencia au ON au.id_asunto = a.id_asunto
 WHERE au.fecha BETWEEN DATE '2026-12-14' AND DATE '2026-12-18'
UNION
SELECT a.num_expediente, a.id_juzgado
  FROM asunto a JOIN termino t ON t.id_asunto = a.id_asunto
 WHERE NOT t.cumplido
   AND t.fecha_vencimiento BETWEEN DATE '2026-12-14' AND DATE '2026-12-18'
 ORDER BY 1;
```

**Resultado:** 12 rows.

```text
num_expediente | id_juzgado
130/2026 | 13
344/2026 | 3
392/2026 | 20
398/2024 | 19
465/2026 | 3
480/2026 | 9
...
```

**Por qué es correcta.** UNION elimina los expedientes que aparecen en ambas ramas; las dos ramas devuelven una sola columna del mismo tipo (compatibilidad de unión).

## 19. INTERSECT

**Pregunta.** ¿Qué abogados han sido Responsables tanto en asuntos civiles como en familiares?

```sql
SELECT ab.cedula, ab.nombre
  FROM abogado ab
 WHERE ab.cedula IN (
        SELECT p.cedula FROM participacion p JOIN asunto a ON a.id_asunto = p.id_asunto
         WHERE p.id_rol = 1 AND a.materia = 'civil'
        INTERSECT
        SELECT p.cedula FROM participacion p JOIN asunto a ON a.id_asunto = p.id_asunto
         WHERE p.id_rol = 1 AND a.materia = 'familiar')
 ORDER BY ab.nombre;
```

**Resultado:** 36 rows.

```text
cedula | nombre
9435347 | Alejandro González Vega
1475855 | Ana Aguilar Castillo
4050000 | Ana Chávez Robles
5275912 | Arturo Gutiérrez Díaz
3340590 | Arturo Torres Chávez
8798195 | Carmen Gutiérrez Flores
...
```

**Por qué es correcta.** Cada rama arroja las cédulas de los Responsables de una materia; INTERSECT deja solo las que aparecen en ambas.

## 20. EXCEPT

**Pregunta.** ¿Qué asuntos activos no tienen audiencias posteriores al 11 de diciembre de 2026?

```sql
SELECT id_asunto FROM asunto WHERE estado = 'activo'
EXCEPT
SELECT id_asunto FROM audiencia WHERE fecha > DATE '2026-12-11'
 ORDER BY 1;
```

**Resultado:** 98 rows.

```text
id_asunto
3
7
8
10
13
20
...
```

**Por qué es correcta.** Todos los activos menos los que sí tienen una audiencia futura; EXCEPT conserva lo que está en la primera rama y no en la segunda.

## 21. Subconsulta escalar en WHERE

**Pregunta.** ¿Qué juicios civiles reclaman más que el promedio de todos los juicios civiles?

```sql
SELECT a.num_expediente, jc.tipo_accion, jc.monto_reclamado
  FROM juicio_civil jc
  JOIN asunto a ON a.id_asunto = jc.id_asunto
 WHERE jc.monto_reclamado > (SELECT AVG(monto_reclamado) FROM juicio_civil)
 ORDER BY jc.monto_reclamado DESC
 LIMIT 15;
```

**Resultado:** 15 rows.

```text
num_expediente | tipo_accion | monto_reclamado
980/2026 | Cumplimiento de contrato | 1911685.02
506/2026 | Otorgamiento y firma de escritura | 1656072.68
465/2026 | Desahucio | 1542778.59
413/2026 | Reivindicatoria | 1378007.00
323/2026 | Usucapión | 1099768.20
548/2026 | Otorgamiento y firma de escritura | 1081030.62
...
```

**Por qué es correcta.** La subconsulta se evalúa una sola vez y devuelve el promedio; la comparación excluye de forma natural a los de monto NULL.

## 22. Subconsulta con IN

**Pregunta.** ¿Cómo se llaman los clientes de asuntos familiares en los que hay menores?

```sql
SELECT DISTINCT p.id_parte, p.nombre_razon_social
  FROM parte p
 WHERE p.id_parte IN (
        SELECT i.id_parte
          FROM intervencion i
          JOIN juicio_familiar jf ON jf.id_asunto = i.id_asunto
         WHERE i.es_cliente AND jf.hay_menores)
 ORDER BY p.nombre_razon_social;
```

**Resultado:** 74 rows.

```text
id_parte | nombre_razon_social
176 | Alejandro Chávez Morales
194 | Ana Pérez Ortega
8 | Ana Rivera Ortega
121 | Arturo Gutiérrez Ortiz
129 | Arturo Reyes González
218 | Carmen Díaz Aguilar
...
```

**Por qué es correcta.** La subconsulta produce los id_parte que son cliente en un asunto con menores; la consulta externa solo traduce esas claves a nombres.

## 23. Subconsulta en FROM (tabla derivada)

**Pregunta.** ¿Cuántas actuaciones tiene en promedio un asunto civil y uno familiar?

```sql
SELECT t.materia, COUNT(*) AS asuntos, ROUND(AVG(t.n), 2) AS actuaciones_por_asunto
  FROM (SELECT a.id_asunto, a.materia, COUNT(x.no_actuacion) AS n
          FROM asunto a
          LEFT JOIN actuacion x ON x.id_asunto = a.id_asunto
         GROUP BY a.id_asunto, a.materia) t
 GROUP BY t.materia
 ORDER BY t.materia;
```

**Resultado:** 2 rows.

```text
materia | asuntos | actuaciones_por_asunto
civil | 150 | 6.31
familiar | 110 | 6.15
```

**Por qué es correcta.** Primero se cuenta por asunto (tabla derivada t) y luego se promedia por materia; promediar directamente sobre actuacion daría otra cosa (promedio por actuación, no por asunto).

## 24. Subconsulta correlacionada con EXISTS

**Pregunta.** ¿Qué abogados han tenido al menos una audiencia en la que se citó para sentencia?

```sql
SELECT ab.cedula, ab.nombre
  FROM abogado ab
 WHERE EXISTS (SELECT 1
                 FROM audiencia au
                WHERE au.cedula = ab.cedula
                  AND au.resultado = 'Se cita para sentencia')
 ORDER BY ab.nombre;
```

**Resultado:** 27 rows.

```text
cedula | nombre
9435347 | Alejandro González Vega
1475855 | Ana Aguilar Castillo
4050000 | Ana Chávez Robles
5275912 | Arturo Gutiérrez Díaz
2037559 | Elena Salazar Torres
4589115 | Fernando Jiménez Rodríguez
...
```

**Por qué es correcta.** EXISTS se evalúa por cada abogado de la consulta externa y basta con que exista una audiencia; no multiplica renglones como lo haría un JOIN.

## 25. División relacional (pregunta con «todos»)

**Pregunta.** ¿Qué abogados participan en todos los asuntos del Juzgado 12.º Civil?

```sql
SELECT ab.cedula, ab.nombre
  FROM abogado ab
 WHERE NOT EXISTS (
        SELECT 1
          FROM asunto a
         WHERE a.id_juzgado = (SELECT id_juzgado FROM juzgado WHERE nombre = 'Juzgado 12.º Civil')
           AND NOT EXISTS (SELECT 1 FROM participacion p
                            WHERE p.id_asunto = a.id_asunto AND p.cedula = ab.cedula))
 ORDER BY ab.nombre;
```

**Resultado:** 1 row.

```text
cedula | nombre
2037559 | Elena Salazar Torres
```

**Por qué es correcta.** «Todos» se expresa como «no existe un asunto del juzgado en el que el abogado no participe». El generador hizo que un abogado participe en los 5 asuntos de ese juzgado y otro en 4 de 5; solo el primero debe aparecer.

## 26. Subconsulta escalar correlacionada

**Pregunta.** ¿Cuándo fue la última actuación de cada uno de los 10 asuntos con actuación más reciente?

```sql
SELECT a.num_expediente,
       (SELECT MAX(x.fecha) FROM actuacion x WHERE x.id_asunto = a.id_asunto) AS ultima_actuacion
  FROM asunto a
 ORDER BY ultima_actuacion DESC, a.num_expediente
 LIMIT 10;
```

**Resultado:** 10 rows.

```text
num_expediente | ultima_actuacion
392/2026 | 2026-12-11
480/2026 | 2026-12-11
92/2026 | 2026-12-11
747/2026 | 2026-12-10
130/2026 | 2026-12-09
322/2025 | 2026-12-09
...
```

**Por qué es correcta.** La subconsulta del SELECT se ejecuta por cada asunto con su id_asunto; MAX(fecha) es la última actuación de ese asunto.

## 27. WITH y dos funciones de ventana

**Pregunta.** ¿Cuáles son los dos asuntos con más actuaciones de cada juzgado civil, con su posición por ROW_NUMBER y por RANK?

```sql
WITH ordenados AS (
  SELECT j.nombre AS juzgado, a.num_expediente, a.total_actuaciones,
         ROW_NUMBER() OVER (PARTITION BY j.id_juzgado ORDER BY a.total_actuaciones DESC, a.id_asunto) AS fila,
         RANK()       OVER (PARTITION BY j.id_juzgado ORDER BY a.total_actuaciones DESC) AS posicion
    FROM asunto a
    JOIN juzgado j ON j.id_juzgado = a.id_juzgado
   WHERE a.materia = 'civil')
SELECT *
  FROM ordenados
 WHERE fila <= 2
 ORDER BY juzgado, fila;
```

**Resultado:** 24 rows.

```text
juzgado | num_expediente | total_actuaciones | fila | posicion
Juzgado 1.º Civil | 484/2023 | 9 | 1 | 1
Juzgado 1.º Civil | 615/2025 | 9 | 2 | 1
Juzgado 10.º Civil | 879/2026 | 9 | 1 | 1
Juzgado 10.º Civil | 213/2026 | 9 | 2 | 1
Juzgado 11.º Civil | 825/2023 | 9 | 1 | 1
Juzgado 11.º Civil | 701/2025 | 9 | 2 | 1
...
```

**Por qué es correcta.** La CTE numera dentro de cada juzgado (PARTITION BY); ROW_NUMBER rompe empates con id_asunto y RANK los deja con la misma posición, por eso pueden diferir.

## 28. Ventana con acumulado

**Pregunta.** ¿Cuántos asuntos nuevos hubo cada mes de 2026 y cuántos van acumulados en el año?

```sql
WITH por_mes AS (
  SELECT date_trunc('month', fecha_inicio)::date AS mes, COUNT(*) AS nuevos
    FROM asunto
   WHERE fecha_inicio >= DATE '2026-01-01'
   GROUP BY 1)
SELECT mes, nuevos, SUM(nuevos) OVER (ORDER BY mes) AS acumulado
  FROM por_mes
 ORDER BY mes;
```

**Resultado:** 11 rows.

```text
mes | nuevos | acumulado
2026-01-01 | 7 | 7
2026-02-01 | 6 | 13
2026-03-01 | 3 | 16
2026-04-01 | 7 | 23
2026-05-01 | 7 | 30
2026-06-01 | 5 | 35
...
```

**Por qué es correcta.** SUM(n) OVER (ORDER BY mes) suma de enero hasta el mes actual; el último acumulado debe igualar el total de asuntos iniciados en 2026.

## 29. Ventana con LAG

**Pregunta.** ¿Cuántos días pasan en promedio entre una actuación y la siguiente, por materia?

```sql
WITH d AS (
  SELECT id_asunto, fecha - LAG(fecha) OVER (PARTITION BY id_asunto ORDER BY no_actuacion) AS dias
    FROM actuacion)
SELECT a.materia, COUNT(d.dias) AS intervalos, ROUND(AVG(d.dias), 1) AS dias_promedio
  FROM d JOIN asunto a ON a.id_asunto = d.id_asunto
 GROUP BY a.materia
 ORDER BY a.materia;
```

**Resultado:** 2 rows.

```text
materia | intervalos | dias_promedio
civil | 797 | 55.7
familiar | 566 | 54.2
```

**Por qué es correcta.** LAG toma la fecha de la actuación anterior del mismo asunto; la primera de cada asunto da NULL y AVG la ignora.

## 30. CASE para clasificar

**Pregunta.** ¿Cuántos términos sin cumplir están vencidos, son urgentes (vencen en 7 días) o están en tiempo, al 11 de diciembre de 2026?

```sql
SELECT CASE
         WHEN fecha_vencimiento <  DATE '2026-12-11' THEN 'vencido'
         WHEN fecha_vencimiento <= DATE '2026-12-18' THEN 'urgente'
         ELSE 'en tiempo'
       END AS situacion,
       COUNT(*) AS terminos
  FROM termino
 WHERE NOT cumplido
 GROUP BY 1
 ORDER BY 2 DESC;
```

**Resultado:** 3 rows.

```text
situacion | terminos
vencido | 131
urgente | 17
en tiempo | 13
```

**Por qué es correcta.** CASE asigna una sola categoría a cada término (los WHEN se evalúan en orden); la suma de las cuentas iguala los términos no cumplidos.

# Prácticas 6-8 · Parte 2 · Álgebra relacional sobre el despacho

Cada consulta se escribe en álgebra (símbolos y texto de RelaX) y se comprueba con su SQL equivalente sobre la **misma muestra** que carga RelaX (`relax/grupo.txt`, esquema `rx`).

**Cómo repetirlo en RelaX:** abre <https://dbis-uibk.github.io/relax/> (o la instancia que use tu curso), pestaña *Group Editor*, pega `relax/grupo.txt` y pulsa *Use Group*. En *Relational Algebra* pega cada expresión de `relax/consultas-relax.txt`. La captura del árbol y del resultado de cada una va en `evidencias/relax/` (las toma quien presenta: no se puede generar desde un script). El número de filas que debe mostrar RelaX es el de la columna *Filas esperadas*.

| # | Operador | Filas esperadas |
|---|---|---|
| 1 | Selección y proyección | 5 |
| 2 | Selección y proyección | 3 |
| 3 | Selección y proyección | 2 |
| 4 | Unión | 7 |
| 5 | Diferencia | 3 |
| 6 | Intersección | 4 |
| 7 | Producto cartesiano | 36 |
| 8 | Reunión natural | 15 |
| 9 | Reunión theta | 12 |
| 10 | Reunión externa | 26 |
| 11 | Agrupación y agregación | 2 |
| 12 | Agrupación y agregación | 12 |
| 13 | División | 1 |

## 1. Selección y proyección

**Pregunta.** ¿Qué expedientes civiles activos hay y cuándo se iniciaron?

**Álgebra.** `π num_expediente, fecha_inicio ( σ estado='activo' ∧ materia='civil' ( asunto ) )`

**RelaX (texto).**
```text
pi num_expediente, fecha_inicio ( sigma estado = 'activo' and materia = 'civil' ( asunto ) )
```

**SQL equivalente.**
```sql
SELECT DISTINCT num_expediente, fecha_inicio FROM asunto WHERE estado = 'activo' AND materia = 'civil';
```

**Resultado en la base (5 filas):**
```text
num_expediente | fecha_inicio
44/2023 | 2023-12-24
700/2025 | 2025-02-09
765/2024 | 2024-12-14
846/2023 | 2023-03-21
981/2024 | 2024-08-07
```

## 2. Selección y proyección

**Pregunta.** ¿Cómo se llaman las personas morales que intervienen en estos asuntos?

**Álgebra.** `π nombre_razon_social ( σ tipo_persona='moral' ( parte ) )`

**RelaX (texto).**
```text
pi nombre_razon_social ( sigma tipo_persona = 'moral' ( parte ) )
```

**SQL equivalente.**
```sql
SELECT DISTINCT nombre_razon_social FROM parte WHERE tipo_persona = 'moral';
```

**Resultado en la base (3 filas):**
```text
nombre_razon_social
Comercializadora Anáhuac 338 S.A. de C.V.
Inmobiliaria Insurgentes 381 S.A. de C.V.
Textiles del Centro 390 S.C.
```

## 3. Selección y proyección

**Pregunta.** ¿Qué acciones civiles reclaman más de 300,000 pesos?

**Álgebra.** `π tipo_accion, monto_reclamado ( σ monto_reclamado>300000 ( juicio_civil ) )`

**RelaX (texto).**
```text
pi tipo_accion, monto_reclamado ( sigma monto_reclamado > 300000 ( juicio_civil ) )
```

**SQL equivalente.**
```sql
SELECT DISTINCT tipo_accion, monto_reclamado FROM juicio_civil WHERE monto_reclamado > 300000;
```

**Resultado en la base (2 filas):**
```text
tipo_accion | monto_reclamado
Cumplimiento de contrato | 384296.09
Otorgamiento y firma de escritura | 462608.69
```

## 4. Unión

**Pregunta.** ¿Qué asuntos están suspendidos o concluidos?

**Álgebra.** `π id_asunto ( σ estado='suspendido' ( asunto ) )  ∪  π id_asunto ( σ estado='concluido' ( asunto ) )`

**RelaX (texto).**
```text
pi id_asunto ( sigma estado = 'suspendido' ( asunto ) ) union pi id_asunto ( sigma estado = 'concluido' ( asunto ) )
```

**SQL equivalente.**
```sql
SELECT id_asunto FROM asunto WHERE estado = 'suspendido' UNION SELECT id_asunto FROM asunto WHERE estado = 'concluido';
```

**Resultado en la base (7 filas):**
```text
id_asunto
153
5
2
154
151
6
...
```

## 5. Diferencia

**Pregunta.** ¿Qué asuntos no tienen ninguna audiencia?

**Álgebra.** `π id_asunto ( asunto )  −  π id_asunto ( audiencia )`

**RelaX (texto).**
```text
pi id_asunto ( asunto ) - pi id_asunto ( audiencia )
```

**SQL equivalente.**
```sql
SELECT id_asunto FROM asunto EXCEPT SELECT id_asunto FROM audiencia;
```

**Resultado en la base (3 filas):**
```text
id_asunto
5
6
7
```

## 6. Intersección

**Pregunta.** ¿Qué abogados tienen audiencias y además han actuado como Apoyo (rol 2)?

**Álgebra.** `π cedula ( audiencia )  ∩  π cedula ( σ id_rol=2 ( participacion ) )`

**RelaX (texto).**
```text
pi cedula ( audiencia ) intersect pi cedula ( sigma id_rol = 2 ( participacion ) )
```

**SQL equivalente.**
```sql
SELECT cedula FROM audiencia INTERSECT SELECT cedula FROM participacion WHERE id_rol = 2;
```

**Resultado en la base (4 filas):**
```text
cedula
9904538
8798195
4589115
9810505
```

## 7. Producto cartesiano

**Pregunta.** ¿Cuántas combinaciones juzgado-rol existen? (por qué casi nunca se usa solo)

**Álgebra.** `π nombre_juzgado, nombre_rol ( juzgado × rol )`

**RelaX (texto).**
```text
pi nombre_juzgado, nombre_rol ( juzgado cross join rol )
```

**SQL equivalente.**
```sql
SELECT DISTINCT nombre_juzgado, nombre_rol FROM juzgado CROSS JOIN rol;
```

**Resultado en la base (36 filas):**
```text
nombre_juzgado | nombre_rol
Juzgado 11.º Civil | Apoyo
Juzgado 11.º Civil | Consultor
Juzgado 11.º Civil | Pasante
Juzgado 11.º Civil | Responsable
Juzgado 11.º Familiar | Apoyo
Juzgado 11.º Familiar | Consultor
...
```

## 8. Reunión natural

**Pregunta.** ¿En qué juzgado y alcaldía se tramita cada asunto?

**Álgebra.** `π num_expediente, nombre_juzgado, alcaldia ( asunto ⋈ juzgado )`

**RelaX (texto).**
```text
pi num_expediente, nombre_juzgado, alcaldia ( asunto join juzgado )
```

**SQL equivalente.**
```sql
SELECT DISTINCT num_expediente, nombre_juzgado, alcaldia FROM asunto NATURAL JOIN juzgado;
```

**Resultado en la base (15 filas):**
```text
num_expediente | nombre_juzgado | alcaldia
808/2024 | Juzgado 12.º Familiar | Tlalpan
780/2025 | Juzgado 11.º Familiar | Iztapalapa
765/2024 | Juzgado 12.º Civil | Cuajimalpa de Morelos
981/2024 | Juzgado 12.º Civil | Cuajimalpa de Morelos
700/2025 | Juzgado 8.º Civil | Iztapalapa
628/2025 | Juzgado 8.º Familiar | La Magdalena Contreras
...
```

## 9. Reunión theta

**Pregunta.** ¿Qué pares de asuntos del mismo juzgado existen, con el primero iniciado antes que el segundo?

**Álgebra.** `π a1.num_expediente, a2.num_expediente ( ρ a1 ( asunto ) ⋈ a1.id_juzgado = a2.id_juzgado ∧ a1.fecha_inicio < a2.fecha_inicio ρ a2 ( asunto ) )`

**RelaX (texto).**
```text
pi a1.num_expediente, a2.num_expediente ( rho a1 ( asunto ) join a1.id_juzgado = a2.id_juzgado and a1.fecha_inicio < a2.fecha_inicio rho a2 ( asunto ) )
```

**SQL equivalente.**
```sql
SELECT DISTINCT a1.num_expediente, a2.num_expediente FROM asunto a1 JOIN asunto a2 ON a1.id_juzgado = a2.id_juzgado AND a1.fecha_inicio < a2.fecha_inicio;
```

**Resultado en la base (12 filas):**
```text
num_expediente | num_expediente
64/2023 | 193/2024
846/2023 | 259/2024
700/2025 | 361/2025
981/2024 | 765/2024
259/2024 | 765/2024
846/2023 | 981/2024
...
```

## 10. Reunión externa

**Pregunta.** ¿Qué asuntos tienen audiencia y cuáles no (con valor nulo)?

**Álgebra.** `π id_asunto, num_expediente, id_audiencia ( asunto ⟕ audiencia )`

**RelaX (texto).**
```text
pi id_asunto, num_expediente, id_audiencia ( asunto left outer join audiencia )
```

**SQL equivalente.**
```sql
SELECT DISTINCT a.id_asunto, a.num_expediente, u.id_audiencia FROM asunto a LEFT JOIN audiencia u ON u.id_asunto = a.id_asunto;
```

**Resultado en la base (26 filas):**
```text
id_asunto | num_expediente | id_audiencia
2 | 822/2023 | 2
152 | 780/2025 | 217
157 | 572/2023 | 227
4 | 765/2024 | 6
7 | 700/2025 | NULL
156 | 628/2025 | 226
...
```

## 11. Agrupación y agregación

**Pregunta.** ¿Cuántos asuntos hay por materia?

**Álgebra.** `γ materia; COUNT(id_asunto)→asuntos ( asunto )`

**RelaX (texto).**
```text
gamma materia; count(id_asunto)->asuntos ( asunto )
```

**SQL equivalente.**
```sql
SELECT materia, COUNT(id_asunto) AS asuntos FROM asunto GROUP BY materia;
```

**Resultado en la base (2 filas):**
```text
materia | asuntos
familiar | 7
civil | 8
```

## 12. Agrupación y agregación

**Pregunta.** ¿Cuántas audiencias tiene cada abogado?

**Álgebra.** `γ cedula; COUNT(id_audiencia)→audiencias ( audiencia )`

**RelaX (texto).**
```text
gamma cedula; count(id_audiencia)->audiencias ( audiencia )
```

**SQL equivalente.**
```sql
SELECT cedula, COUNT(id_audiencia) AS audiencias FROM audiencia GROUP BY cedula;
```

**Resultado en la base (12 filas):**
```text
cedula | audiencias
2037559 | 7
9435347 | 2
9810505 | 1
1211614 | 1
7472619 | 1
2698364 | 2
...
```

## 13. División

**Pregunta.** ¿Qué abogados participan en todos los asuntos del juzgado 12?

**Álgebra.** `π cedula, id_asunto ( participacion )  ÷  π id_asunto ( σ id_juzgado=12 ( asunto ) )`

**RelaX (texto).**
```text
pi cedula, id_asunto ( participacion ) / pi id_asunto ( sigma id_juzgado = 12 ( asunto ) )
```

**SQL equivalente.**
```sql
SELECT DISTINCT p.cedula FROM participacion p WHERE NOT EXISTS (SELECT 1 FROM asunto s WHERE s.id_juzgado = 12 AND NOT EXISTS (SELECT 1 FROM participacion q WHERE q.cedula = p.cedula AND q.id_asunto = s.id_asunto));
```

**Resultado en la base (1 filas):**
```text
cedula
2037559
```

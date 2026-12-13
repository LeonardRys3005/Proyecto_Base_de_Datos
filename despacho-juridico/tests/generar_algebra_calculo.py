#!/usr/bin/env python3
"""Genera algebra/algebra.md, calculo/calculo-relacional.md y relax/consultas-relax.txt.
El álgebra se comprueba sobre el esquema rx (la misma muestra que RelaX); el cálculo, sobre la base completa.
Antes:  python3 relax/exportar_grupo.py --esquema"""
import os, psycopg2
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
con = psycopg2.connect("")
def correr(sql, rx):
    cur = con.cursor()
    cur.execute("SET search_path = " + ("rx" if rx else "public"))
    cur.execute(sql)
    return [d[0] for d in cur.description], cur.fetchall()
def tabla(cols, filas, n=6):
    t = " | ".join(cols) + "\n" + "\n".join(" | ".join("NULL" if v is None else str(v) for v in f) for f in filas[:n])
    return t + ("\n..." if len(filas) > n else "")

# (operador, pregunta, simbolos, relax, sql)
ALG = [
("Selección y proyección", "¿Qué expedientes civiles activos hay y cuándo se iniciaron?",
 "π num_expediente, fecha_inicio ( σ estado='activo' ∧ materia='civil' ( asunto ) )",
 "pi num_expediente, fecha_inicio ( sigma estado = 'activo' and materia = 'civil' ( asunto ) )",
 "SELECT DISTINCT num_expediente, fecha_inicio FROM asunto WHERE estado = 'activo' AND materia = 'civil'"),
("Selección y proyección", "¿Cómo se llaman las personas morales que intervienen en estos asuntos?",
 "π nombre_razon_social ( σ tipo_persona='moral' ( parte ) )",
 "pi nombre_razon_social ( sigma tipo_persona = 'moral' ( parte ) )",
 "SELECT DISTINCT nombre_razon_social FROM parte WHERE tipo_persona = 'moral'"),
("Selección y proyección", "¿Qué acciones civiles reclaman más de 300,000 pesos?",
 "π tipo_accion, monto_reclamado ( σ monto_reclamado>300000 ( juicio_civil ) )",
 "pi tipo_accion, monto_reclamado ( sigma monto_reclamado > 300000 ( juicio_civil ) )",
 "SELECT DISTINCT tipo_accion, monto_reclamado FROM juicio_civil WHERE monto_reclamado > 300000"),
("Unión", "¿Qué asuntos están suspendidos o concluidos?",
 "π id_asunto ( σ estado='suspendido' ( asunto ) )  ∪  π id_asunto ( σ estado='concluido' ( asunto ) )",
 "pi id_asunto ( sigma estado = 'suspendido' ( asunto ) ) union pi id_asunto ( sigma estado = 'concluido' ( asunto ) )",
 "SELECT id_asunto FROM asunto WHERE estado = 'suspendido' UNION SELECT id_asunto FROM asunto WHERE estado = 'concluido'"),
("Diferencia", "¿Qué asuntos no tienen ninguna audiencia?",
 "π id_asunto ( asunto )  −  π id_asunto ( audiencia )",
 "pi id_asunto ( asunto ) - pi id_asunto ( audiencia )",
 "SELECT id_asunto FROM asunto EXCEPT SELECT id_asunto FROM audiencia"),
("Intersección", "¿Qué abogados tienen audiencias y además han actuado como Apoyo (rol 2)?",
 "π cedula ( audiencia )  ∩  π cedula ( σ id_rol=2 ( participacion ) )",
 "pi cedula ( audiencia ) intersect pi cedula ( sigma id_rol = 2 ( participacion ) )",
 "SELECT cedula FROM audiencia INTERSECT SELECT cedula FROM participacion WHERE id_rol = 2"),
("Producto cartesiano", "¿Cuántas combinaciones juzgado-rol existen? (por qué casi nunca se usa solo)",
 "π nombre_juzgado, nombre_rol ( juzgado × rol )",
 "pi nombre_juzgado, nombre_rol ( juzgado cross join rol )",
 "SELECT DISTINCT nombre_juzgado, nombre_rol FROM juzgado CROSS JOIN rol"),
("Reunión natural", "¿En qué juzgado y alcaldía se tramita cada asunto?",
 "π num_expediente, nombre_juzgado, alcaldia ( asunto ⋈ juzgado )",
 "pi num_expediente, nombre_juzgado, alcaldia ( asunto join juzgado )",
 "SELECT DISTINCT num_expediente, nombre_juzgado, alcaldia FROM asunto NATURAL JOIN juzgado"),
("Reunión theta", "¿Qué pares de asuntos del mismo juzgado existen, con el primero iniciado antes que el segundo?",
 "π a1.num_expediente, a2.num_expediente ( ρ a1 ( asunto ) ⋈ a1.id_juzgado = a2.id_juzgado ∧ a1.fecha_inicio < a2.fecha_inicio ρ a2 ( asunto ) )",
 "pi a1.num_expediente, a2.num_expediente ( rho a1 ( asunto ) join a1.id_juzgado = a2.id_juzgado and a1.fecha_inicio < a2.fecha_inicio rho a2 ( asunto ) )",
 "SELECT DISTINCT a1.num_expediente, a2.num_expediente FROM asunto a1 JOIN asunto a2 ON a1.id_juzgado = a2.id_juzgado AND a1.fecha_inicio < a2.fecha_inicio"),
("Reunión externa", "¿Qué asuntos tienen audiencia y cuáles no (con valor nulo)?",
 "π id_asunto, num_expediente, id_audiencia ( asunto ⟕ audiencia )",
 "pi id_asunto, num_expediente, id_audiencia ( asunto left outer join audiencia )",
 "SELECT DISTINCT a.id_asunto, a.num_expediente, u.id_audiencia FROM asunto a LEFT JOIN audiencia u ON u.id_asunto = a.id_asunto"),
("Agrupación y agregación", "¿Cuántos asuntos hay por materia?",
 "γ materia; COUNT(id_asunto)→asuntos ( asunto )",
 "gamma materia; count(id_asunto)->asuntos ( asunto )",
 "SELECT materia, COUNT(id_asunto) AS asuntos FROM asunto GROUP BY materia"),
("Agrupación y agregación", "¿Cuántas audiencias tiene cada abogado?",
 "γ cedula; COUNT(id_audiencia)→audiencias ( audiencia )",
 "gamma cedula; count(id_audiencia)->audiencias ( audiencia )",
 "SELECT cedula, COUNT(id_audiencia) AS audiencias FROM audiencia GROUP BY cedula"),
("División", "¿Qué abogados participan en todos los asuntos del juzgado 12?",
 "π cedula, id_asunto ( participacion )  ÷  π id_asunto ( σ id_juzgado=12 ( asunto ) )",
 "pi cedula, id_asunto ( participacion ) / pi id_asunto ( sigma id_juzgado = 12 ( asunto ) )",
 "SELECT DISTINCT p.cedula FROM participacion p WHERE NOT EXISTS (SELECT 1 FROM asunto s WHERE s.id_juzgado = 12 AND NOT EXISTS (SELECT 1 FROM participacion q WHERE q.cedula = p.cedula AND q.id_asunto = s.id_asunto))"),
]
md = ["# Prácticas 6-8 · Parte 2 · Álgebra relacional sobre el despacho\n",
      "Cada consulta se escribe en álgebra (símbolos y texto de RelaX) y se comprueba con su SQL equivalente sobre la **misma muestra** que carga RelaX (`relax/grupo.txt`, esquema `rx`).\n",
      "**Cómo repetirlo en RelaX:** abre <https://dbis-uibk.github.io/relax/> (o la instancia que use tu curso), pestaña *Group Editor*, pega `relax/grupo.txt` y pulsa *Use Group*. En *Relational Algebra* pega cada expresión de `relax/consultas-relax.txt`. "
      "La captura del árbol y del resultado de cada una va en `evidencias/relax/` (las toma quien presenta: no se puede generar desde un script). "
      "El número de filas que debe mostrar RelaX es el de la columna *Filas esperadas*.\n",
      "| # | Operador | Filas esperadas |\n|---|---|---|"]
cuerpo, rl = [], ["-- Consultas para RelaX. Cargar antes relax/grupo.txt (Group Editor -> Use Group).",
                  "-- Una por una en la pestaña Relational Algebra. Si RelaX rechaza una forma (división, rho), consulta la ayuda del editor.\n"]
for i, (op, preg, sim, rlx, sql) in enumerate(ALG, 1):
    cols, filas = correr(sql, True)
    md.append(f"| {i} | {op} | {len(filas)} |")
    cuerpo += [f"## {i}. {op}\n", f"**Pregunta.** {preg}\n", f"**Álgebra.** `{sim}`\n",
               f"**RelaX (texto).**\n```text\n{rlx}\n```\n", f"**SQL equivalente.**\n```sql\n{sql};\n```\n",
               f"**Resultado en la base ({len(filas)} filas):**\n```text\n{tabla(cols, filas)}\n```\n"]
    rl += [f"-- {i}. {op}: {preg}", rlx, ""]
open(f"{R}/algebra/algebra.md", "w", encoding="utf-8").write("\n".join(md) + "\n\n" + "\n".join(cuerpo))
open(f"{R}/relax/consultas-relax.txt", "w", encoding="utf-8").write("\n".join(rl))

CAL = [
("Cuantificador existencial (∃)", "¿Qué abogados han tenido al menos una audiencia?",
 "{ a.nombre | abogado(a) ∧ ∃u ( audiencia(u) ∧ u.cedula = a.cedula ) }",
 "SELECT a.nombre FROM abogado a WHERE EXISTS (SELECT 1 FROM audiencia u WHERE u.cedula = a.cedula) ORDER BY 1"),
("Cuantificador universal (∀), vía ¬∃¬ — es la división", "¿Qué abogados participan en todos los asuntos del Juzgado 12.º Civil?",
 "{ a.cedula | abogado(a) ∧ ∀s ( ( asunto(s) ∧ s.id_juzgado = 12 ) → ∃p ( participacion(p) ∧ p.id_asunto = s.id_asunto ∧ p.cedula = a.cedula ) ) }\n"
 "equivale a:  { a.cedula | abogado(a) ∧ ¬∃s ( asunto(s) ∧ s.id_juzgado = 12 ∧ ¬∃p ( participacion(p) ∧ p.id_asunto = s.id_asunto ∧ p.cedula = a.cedula ) ) }",
 "SELECT a.cedula FROM abogado a WHERE NOT EXISTS (SELECT 1 FROM asunto s WHERE s.id_juzgado = 12 AND NOT EXISTS (SELECT 1 FROM participacion p WHERE p.id_asunto = s.id_asunto AND p.cedula = a.cedula)) ORDER BY 1"),
("Dos cuantificadores ∃ encadenados", "¿Quiénes son los clientes de asuntos familiares con menores?",
 "{ p.nombre_razon_social | parte(p) ∧ ∃i ∃f ( intervencion(i) ∧ juicio_familiar(f) ∧ i.id_parte = p.id_parte ∧ i.es_cliente ∧ i.id_asunto = f.id_asunto ∧ f.hay_menores ) }",
 "SELECT DISTINCT p.nombre_razon_social FROM parte p WHERE EXISTS (SELECT 1 FROM intervencion i, juicio_familiar f WHERE i.id_parte = p.id_parte AND i.es_cliente AND i.id_asunto = f.id_asunto AND f.hay_menores) ORDER BY 1"),
("Negación de un existencial (¬∃)", "¿Qué asuntos activos no tienen ninguna audiencia?",
 "{ s.num_expediente | asunto(s) ∧ s.estado = 'activo' ∧ ¬∃u ( audiencia(u) ∧ u.id_asunto = s.id_asunto ) }",
 "SELECT s.num_expediente FROM asunto s WHERE s.estado = 'activo' AND NOT EXISTS (SELECT 1 FROM audiencia u WHERE u.id_asunto = s.id_asunto) ORDER BY 1"),
("CÁLCULO DE DOMINIOS", "¿Qué juzgados (nombre y alcaldía) tienen al menos un asunto suspendido?",
 "{ ⟨n, al⟩ | ∃i ∃d ∃e ∃f ∃m ( juzgado⟨i, n, al, d⟩ ∧ asunto⟨_, i, e, f, 'suspendido', m, _⟩ ) }",
 "SELECT DISTINCT j.nombre, j.alcaldia FROM juzgado j WHERE EXISTS (SELECT 1 FROM asunto a WHERE a.id_juzgado = j.id_juzgado AND a.estado = 'suspendido') ORDER BY 1"),
]
c = ["# Práctica 9-12 · Parte 1 · Cálculo relacional sobre el despacho\n",
     "Cinco consultas del proyecto. Las variables de tupla se escriben `a`, `s`, `u`…; `R(t)` significa «la tupla `t` está en la relación `R`». "
     "La consulta 2 es la **misma división** que en `algebra/algebra.md` (consulta 13) y en `consultas/25-division-no-exists.sql`: aquí en cálculo, allá en álgebra y SQL. "
     "La consulta 5 está en **cálculo de dominios** (variables sobre valores, no sobre tuplas; `_` es «cualquier valor»).\n",
     "Regla de traducción a SQL: `∃` → `EXISTS`; `∀x(P→Q)` → `NOT EXISTS (x que cumple P y NO cumple Q)`; `¬∃` → `NOT EXISTS`. "
     "RelaX tiene una pestaña de cálculo de tuplas; si su sintaxis difiere de la notación matemática de este archivo, la que se entrega es la matemática y el SQL se comprueba contra la base.\n"]
for i, (tipo_, preg, calc, sql) in enumerate(CAL, 1):
    cols, filas = correr(sql, False)
    c += [f"## {i}. {tipo_}\n", f"**Pregunta.** {preg}\n", f"**Cálculo.**\n```text\n{calc}\n```\n",
          f"**SQL.**\n```sql\n{sql};\n```\n", f"**Resultado en la base completa ({len(filas)} filas):**\n```text\n{tabla(cols, filas)}\n```\n"]
open(f"{R}/calculo/calculo-relacional.md", "w", encoding="utf-8").write("\n".join(c))
print("listo")

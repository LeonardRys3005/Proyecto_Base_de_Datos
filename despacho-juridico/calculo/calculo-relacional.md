# Práctica 9-12 · Parte 1 · Cálculo relacional sobre el despacho

Cinco consultas del proyecto. Las variables de tupla se escriben `a`, `s`, `u`…; `R(t)` significa «la tupla `t` está en la relación `R`». La consulta 2 es la **misma división** que en `algebra/algebra.md` (consulta 13) y en `consultas/25-division-no-exists.sql`: aquí en cálculo, allá en álgebra y SQL. La consulta 5 está en **cálculo de dominios** (variables sobre valores, no sobre tuplas; `_` es «cualquier valor»).

Regla de traducción a SQL: `∃` → `EXISTS`; `∀x(P→Q)` → `NOT EXISTS (x que cumple P y NO cumple Q)`; `¬∃` → `NOT EXISTS`. RelaX tiene una pestaña de cálculo de tuplas; si su sintaxis difiere de la notación matemática de este archivo, la que se entrega es la matemática y el SQL se comprueba contra la base.

## 1. Cuantificador existencial (∃)

**Pregunta.** ¿Qué abogados han tenido al menos una audiencia?

**Cálculo.**
```text
{ a.nombre | abogado(a) ∧ ∃u ( audiencia(u) ∧ u.cedula = a.cedula ) }
```

**SQL.**
```sql
SELECT a.nombre FROM abogado a WHERE EXISTS (SELECT 1 FROM audiencia u WHERE u.cedula = a.cedula) ORDER BY 1;
```

**Resultado en la base completa (40 filas):**
```text
nombre
Alejandro González Vega
Ana Aguilar Castillo
Ana Chávez Robles
Arturo Gutiérrez Díaz
Arturo Torres Chávez
Carmen Gutiérrez Flores
...
```

## 2. Cuantificador universal (∀), vía ¬∃¬ — es la división

**Pregunta.** ¿Qué abogados participan en todos los asuntos del Juzgado 12.º Civil?

**Cálculo.**
```text
{ a.cedula | abogado(a) ∧ ∀s ( ( asunto(s) ∧ s.id_juzgado = 12 ) → ∃p ( participacion(p) ∧ p.id_asunto = s.id_asunto ∧ p.cedula = a.cedula ) ) }
equivale a:  { a.cedula | abogado(a) ∧ ¬∃s ( asunto(s) ∧ s.id_juzgado = 12 ∧ ¬∃p ( participacion(p) ∧ p.id_asunto = s.id_asunto ∧ p.cedula = a.cedula ) ) }
```

**SQL.**
```sql
SELECT a.cedula FROM abogado a WHERE NOT EXISTS (SELECT 1 FROM asunto s WHERE s.id_juzgado = 12 AND NOT EXISTS (SELECT 1 FROM participacion p WHERE p.id_asunto = s.id_asunto AND p.cedula = a.cedula)) ORDER BY 1;
```

**Resultado en la base completa (1 filas):**
```text
cedula
2037559
```

## 3. Dos cuantificadores ∃ encadenados

**Pregunta.** ¿Quiénes son los clientes de asuntos familiares con menores?

**Cálculo.**
```text
{ p.nombre_razon_social | parte(p) ∧ ∃i ∃f ( intervencion(i) ∧ juicio_familiar(f) ∧ i.id_parte = p.id_parte ∧ i.es_cliente ∧ i.id_asunto = f.id_asunto ∧ f.hay_menores ) }
```

**SQL.**
```sql
SELECT DISTINCT p.nombre_razon_social FROM parte p WHERE EXISTS (SELECT 1 FROM intervencion i, juicio_familiar f WHERE i.id_parte = p.id_parte AND i.es_cliente AND i.id_asunto = f.id_asunto AND f.hay_menores) ORDER BY 1;
```

**Resultado en la base completa (74 filas):**
```text
nombre_razon_social
Alejandro Chávez Morales
Ana Pérez Ortega
Ana Rivera Ortega
Arturo Gutiérrez Ortiz
Arturo Reyes González
Carmen Díaz Aguilar
...
```

## 4. Negación de un existencial (¬∃)

**Pregunta.** ¿Qué asuntos activos no tienen ninguna audiencia?

**Cálculo.**
```text
{ s.num_expediente | asunto(s) ∧ s.estado = 'activo' ∧ ¬∃u ( audiencia(u) ∧ u.id_asunto = s.id_asunto ) }
```

**SQL.**
```sql
SELECT s.num_expediente FROM asunto s WHERE s.estado = 'activo' AND NOT EXISTS (SELECT 1 FROM audiencia u WHERE u.id_asunto = s.id_asunto) ORDER BY 1;
```

**Resultado en la base completa (17 filas):**
```text
num_expediente
102/2023
179/2025
202/2026
302/2025
448/2025
457/2026
...
```

## 5. CÁLCULO DE DOMINIOS

**Pregunta.** ¿Qué juzgados (nombre y alcaldía) tienen al menos un asunto suspendido?

**Cálculo.**
```text
{ ⟨n, al⟩ | ∃i ∃d ∃e ∃f ∃m ( juzgado⟨i, n, al, d⟩ ∧ asunto⟨_, i, e, f, 'suspendido', m, _⟩ ) }
```

**SQL.**
```sql
SELECT DISTINCT j.nombre, j.alcaldia FROM juzgado j WHERE EXISTS (SELECT 1 FROM asunto a WHERE a.id_juzgado = j.id_juzgado AND a.estado = 'suspendido') ORDER BY 1;
```

**Resultado en la base completa (19 filas):**
```text
nombre | alcaldia
Juzgado 1.º Civil | Coyoacán
Juzgado 1.º Familiar | Gustavo A. Madero
Juzgado 10.º Civil | Venustiano Carranza
Juzgado 10.º Familiar | Coyoacán
Juzgado 11.º Civil | Azcapotzalco
Juzgado 11.º Familiar | Iztapalapa
...
```

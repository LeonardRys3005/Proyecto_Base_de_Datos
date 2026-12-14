# Conversion of the EER to the relational model

(Texto en español; the README is in English as the template requires.) Relational diagram: [`img/parcial-1/03-relacional.png`](img/parcial-1/03-relacional.png). DDL executed: `db/migrations/001-esquema.sql` plus `002`…`006` in the repository.

Modelo relacional legible: `img/diagrama-relacional.png` (fuente `img/diagrama-relacional.mmd`). DDL ejecutado: `/db/migrations/001-esquema.sql` más `002`…`006` (dominios, reglas, procedimientos, vistas, permisos).

| Elemento del EER | Representación | Dónde se garantiza |
|---|---|---|
| Entidades fuertes (Juzgado, Abogado, Rol, Parte, Asunto) | Una tabla con PK: `juzgado(id_juzgado)`, `abogado(cedula)`, `rol(id_rol)`, `parte(id_parte)`, `asunto(id_asunto)` | `PRIMARY KEY` |
| Entidad débil Actuación (depende de Asunto) | `actuacion(id_asunto, no_actuacion)`: PK compuesta que incluye la clave del dueño; `FK → asunto` | `PRIMARY KEY` + `FOREIGN KEY` |
| Entidad débil Término (depende de Actuación) | `termino(id_asunto, no_actuacion, no_termino)`; `FK (id_asunto,no_actuacion) → actuacion` | ídem |
| Juzgado 1:N Asunto (mín. 1 del lado Asunto) | `asunto.id_juzgado NOT NULL`, `FK → juzgado` | `NOT NULL` + `FK` |
| Parte N:M Asunto con atributos (rol procesal) | Tabla `intervencion(id_asunto,id_parte,…)` con `rol_procesal IN ('actor','demandado','tercero')` | `PK` compuesta, `FK` ×2, `CHECK` |
| Relación ternaria Asunto–Abogado–Rol | Tabla `participacion(id_asunto, cedula, id_rol)` con tres `FK` | `PK` compuesta + `FK` |
| Audiencia (la atiende un abogado con un rol en ese asunto) | `audiencia` con `FK (id_asunto,cedula,id_rol) → participacion` | `FOREIGN KEY` compuesta |
| Atributo multivaluado teléfono / correo de Parte | Tablas `telefono_parte`, `correo_parte` con `FK → parte` | `FK` + `CHECK` de formato |
| Atributo compuesto domicilio | Columnas `calle_numero`, `colonia`, `codigo_postal` en `parte` | `CHECK` del código postal y `ck_parte_domicilio_completo` |
| Atributo derivado total de actuaciones | `asunto.total_actuaciones` | `trg_actuacion_total` (redundancia deliberada, documentada) |

### Generalizaciones
Estrategia: **una tabla para el supertipo y una por subtipo** (la PK del subtipo es también FK al supertipo), con **discriminador** replicado en el subtipo.

| Jerarquía | Supertipo / subtipos | Disjunta o solapada | Total o parcial | Dónde se garantiza |
|---|---|---|---|---|
| Parte | `parte` ← `persona_fisica`, `persona_moral` | **Disjunta** | **Total** | *Disjunta:* `parte.tipo_persona` es único por parte y cada subtipo exige `CHECK (tipo_persona='fisica'/'moral')` y `FK (id_parte, tipo_persona) → parte(id_parte, tipo_persona)`, por lo que una misma parte no puede estar en ambos subtipos. *Total:* **no** la impone una restricción declarativa (PostgreSQL no tiene "al menos una fila en alguna de estas tablas"); la garantizan el procedimiento de alta y la prueba de datos (partes sin subtipo = 0). |
| Asunto | `asunto` ← `juicio_civil`, `juicio_familiar` | **Disjunta** | **Total** | *Disjunta:* `asunto.materia` + `UNIQUE (id_asunto, materia)` + `FK (id_asunto, materia)` y `CHECK (materia='civil'/'familiar')` en cada subtipo. *Total:* `registrar_asunto` inserta supertipo y subtipo en la misma transacción; consulta de verificación: asuntos sin subtipo = 0. Si se necesitara garantía declarativa estricta habría que usar una restricción diferida o un disparador de constraint. |

Pruebas: `/tests/02-referencial.sql`, `/docs/pruebas-referenciales.md`.


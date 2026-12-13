# Prácticas 6-8 · Parte 1 · Dependencias funcionales y normalización (despacho)

Las dependencias salen de las **reglas del negocio** (columna «Regla»), no de mirar filas de ejemplo. La comprobación con datos (`demo-descomposicion.sql`) solo confirma que los datos no las contradicen.

## 1.1 Pautas de diseño: «cada fila es…» y revisión contra las cuatro pautas

Pautas: **S** semántica clara · **A** sin anomalías · **N** pocos nulos · **T** sin tuplas espurias.

| Tabla | Cada fila es… | S | A | N | T | Observación |
|---|---|---|---|---|---|---|
| `juzgado` | un juzgado | ✓ | ✓ | ✓ | ✓ | |
| `abogado` | un abogado, identificado por su cédula | ✓ | ✓ | ✓ (especialidad puede faltar) | ✓ | |
| `rol` | un rol que puede tener un abogado en un asunto | ✓ | ✓ | ✓ | ✓ | |
| `parte` | una persona (física o moral) que puede intervenir en asuntos | ✓ | ✓ | **⚠ domicilio** (10 % nulos) | ✓ | los tres campos del domicilio van juntos o ninguno (`ck_parte_domicilio_completo`) |
| `persona_fisica` / `persona_moral` | los datos propios de una parte según su tipo | ✓ | ✓ | ⚠ `curp`, `rfc` opcionales | ✓ | la jerarquía con una tabla por subtipo evita las columnas siempre nulas de una tabla única |
| `telefono_parte`, `correo_parte` | un teléfono / correo de una parte | ✓ | ✓ | ✓ | ✓ | el atributo multivaluado en su tabla evita `telefono1, telefono2…` |
| `asunto` | un expediente en un juzgado | ✓ | **✗ `total_actuaciones`** | ✓ | ✓ | dato derivado duplicado a propósito (disparador 4): anomalía de actualización controlada |
| `juicio_civil` / `juicio_familiar` | los datos propios de un asunto civil / familiar | ✓ | ✓ | ⚠ `monto_reclamado` | ✓ | |
| `intervencion` | la participación de una parte en un asunto con un rol procesal | ✓ | ✓ | ✓ | ✓ | |
| `participacion` | un abogado con un rol en un asunto | ✓ | ✓ | ✓ | ✓ | tabla toda-clave |
| `actuacion` | un acto procesal numerado de un expediente | ✓ | ✓ | ⚠ `descripcion` | ✓ | |
| `termino` | un plazo que nace de una actuación | ✓ | ✓ | ✓ | ✓ | |
| `audiencia` | una audiencia que atiende un abogado con un rol en un asunto | ✓ | ✓ | ⚠ `resultado` (nulo hasta que ocurre) | ✓ | |
| `bitacora_asunto` | un cambio de estado de un asunto | ✓ | ✓ | ✓ | ✓ | |

## 1.2 El conjunto F de dependencias funcionales

| # | Dependencia | Regla del negocio |
|---|---|---|
| 1 | `id_juzgado → nombre, alcaldia, domicilio` | cada juzgado tiene un nombre, una alcaldía y un domicilio |
| 2 | `nombre → id_juzgado` | no hay dos juzgados con el mismo nombre (`uq_juzgado_nombre`) |
| 3 | `cedula → nombre, especialidad` | la cédula identifica a un abogado |
| 4 | `id_rol → nombre_rol`; `nombre_rol → id_rol` | los roles son un catálogo con nombres únicos |
| 5 | `id_parte → tipo_persona, nombre_razon_social, calle_numero, colonia, codigo_postal` | una parte tiene un solo domicilio |
| 6 | `id_parte → curp, fecha_nacimiento` (física); `curp → id_parte` | una CURP identifica a una persona |
| 7 | `id_parte → rfc, representante_legal` (moral); `rfc → id_parte` | un RFC identifica a una empresa |
| 8 | `id_asunto → id_juzgado, num_expediente, fecha_inicio, estado, materia, total_actuaciones` | un asunto tiene un solo juzgado, estado y materia |
| 9 | `id_juzgado, num_expediente → id_asunto` | un expediente es único en su juzgado |
| 10 | `id_asunto → tipo_accion, monto_reclamado` (civil); `id_asunto → tipo_tramite, hay_menores` (familiar) | un asunto tiene una sola acción o trámite |
| 11 | `id_asunto, id_parte → rol_procesal, es_cliente` | el rol de una parte es **por asunto** (la misma persona puede ser actor en uno y demandado en otro) |
| 12 | `id_asunto, no_actuacion → fecha, tipo, descripcion` | la actuación se identifica por su número dentro del expediente |
| 13 | `id_asunto, no_actuacion, no_termino → fecha_vencimiento, cumplido` | |
| 14 | `id_audiencia → id_asunto, cedula, id_rol, fecha, hora, sala, resultado` | |
| 15 | `cedula, fecha, hora → id_audiencia` | un abogado no puede estar en dos audiencias a la vez |

**No se declara** `colonia → codigo_postal` aunque en los datos de ejemplo parezca cumplirse: una colonia puede abarcar varios códigos postales; deducirla de unas filas sería el error que la práctica advierte.

### Cierre de atributos y claves candidatas (paso a paso)

**`audiencia`** (R = id_audiencia, id_asunto, cedula, id_rol, fecha, hora, sala, resultado), F = {14, 15}.

- `{id_audiencia}⁺`: empieza en {id_audiencia}; por (14) agrega id_asunto, cedula, id_rol, fecha, hora, sala, resultado → **todos los atributos**. Es superclave y, como tiene un solo atributo, es clave candidata.
- `{cedula, fecha, hora}⁺`: empieza en {cedula, fecha, hora}; por (15) agrega id_audiencia; por (14) agrega el resto → **todos**. ¿Hay un subconjunto propio que baste? `{cedula, fecha}⁺ = {cedula, fecha}` y `{cedula, hora}⁺ = {cedula, hora}` (ninguna dependencia aplica) → ninguno. Es **clave candidata** minimal.
- Claves candidatas de `audiencia`: `{id_audiencia}` y `{cedula, fecha, hora}`.

**`asunto`**: `{id_asunto}⁺` = todos por (8). `{id_juzgado, num_expediente}⁺` = {…, id_asunto} por (9) y el resto por (8). Claves: `{id_asunto}` y `{id_juzgado, num_expediente}`.

### Conjunto mínimo de F (para `audiencia`)

1. **Lados derechos simples:** (14) se separa en 7 dependencias `id_audiencia → X`, más `cedula, fecha, hora → id_audiencia`: 8 dependencias.
2. **Sin atributos sobrantes del lado izquierdo:** en `cedula, fecha, hora → id_audiencia` se prueba quitar cada atributo: `{cedula, fecha}⁺` y `{cedula, hora}⁺` y `{fecha, hora}⁺` no contienen `id_audiencia` → ninguno sobra.
3. **Sin dependencias redundantes:** para cada una se calcula el cierre sin ella. Por ejemplo, sin `id_audiencia → sala`: `{id_audiencia}⁺` con las demás = {id_audiencia, id_asunto, cedula, id_rol, fecha, hora, resultado}: **no** contiene `sala` → no es redundante. Lo mismo con las otras seis. Sin `cedula, fecha, hora → id_audiencia`: `{cedula, fecha, hora}⁺` = {cedula, fecha, hora} → no es redundante.
**Conjunto mínimo = las 8 dependencias.**

Ejemplo **con** redundancia (la tabla plana de abajo): si alguien agrega `id_asunto → alcaldia`, se elimina porque `{id_asunto}⁺` sin ella ya contiene `alcaldia` por la cadena `id_asunto → id_juzgado → alcaldia`.

### Equivalencia con el conjunto de otro equipo (1.2.4)

Pendiente de hacer con un compañero. El procedimiento: para cada dependencia `X → Y` de mi conjunto F, calcular `X⁺` con el conjunto G del otro; si `Y ⊆ X⁺` para todas, `F ⊆ G⁺`; repetir al revés; si ambas, **F ≡ G**.

## 1.3 Formas normales

| Tabla | Forma | Justificación |
|---|---|---|
| `juzgado`, `abogado`, `rol`, `parte`, `persona_*`, `telefono_parte`, `correo_parte`, `juicio_*`, `termino`, `bitacora_asunto` | **BCNF** | cada determinante (`id_*`, `cedula`, y las claves candidatas únicas como `nombre`, `curp`, `rfc`) es superclave |
| `participacion` | **BCNF** | toda-clave: sin dependencias no triviales |
| `intervencion` | **BCNF** | solo `(id_asunto, id_parte)` determina; `rol_procesal` y `es_cliente` dependen de la clave completa, no de una parte (es la razón de ponerlos aquí y no en `parte`) |
| `actuacion` | **BCNF** | clave `(id_asunto, no_actuacion)`; nada más determina |
| `audiencia` | **BCNF** | los dos determinantes (`id_audiencia`, `(cedula, fecha, hora)`) son claves candidatas |
| `asunto` | **BCNF** formalmente; `total_actuaciones` es **derivado** | `total_actuaciones` depende de la clave, pero también es calculable desde `actuacion`: redundancia fuera del modelo de dependencias, controlada por el disparador 4 |

**El esquema actual ya está en BCNF** (3FN y BCNF coinciden aquí porque todos los determinantes son superclaves). Por eso, como pide el ejercicio, se **normaliza una tabla desnormalizada a propósito**.

### La tabla plana `audiencia_plana`

Una fila por audiencia con todo repetido: `id_audiencia, id_asunto, num_expediente, id_juzgado, nombre_juzgado, alcaldia, cedula, nombre_abogado, especialidad, id_rol, nombre_rol, fecha, hora, sala`.

F de la plana (de las reglas de arriba): `id_audiencia → id_asunto, cedula, id_rol, fecha, hora, sala` · `id_asunto → num_expediente, id_juzgado` · `id_juzgado → nombre_juzgado, alcaldia` · `cedula → nombre_abogado, especialidad` · `id_rol → nombre_rol`.

- **Clave:** `{id_audiencia}⁺` = todos (cadena de las cinco dependencias) → clave única.
- **1FN:** sí (valores atómicos). **2FN:** sí (la clave es de un solo atributo, no hay dependencias parciales). **3FN: no.** Dependencias transitivas: `id_audiencia → id_asunto → num_expediente, id_juzgado`; `id_asunto → id_juzgado → nombre_juzgado, alcaldia`; `id_audiencia → cedula → nombre_abogado, especialidad`; `id_audiencia → id_rol → nombre_rol`.
- **Anomalía real** (medida en `evidencias/normalizacion.txt`): cambiar la alcaldía de un solo juzgado obliga a modificar hasta **30 filas** (el «Juzgado 11.º Civil» aparece en 30 audiencias); si se olvida una, la base se contradice.

### Descomposición (algoritmo de síntesis a 3FN, un paso por dependencia)

| Paso | Dependencia que se saca | Tabla nueva (clave subrayada) |
|---|---|---|
| 1 | `id_rol → nombre_rol` | `n_rol(`<u>id_rol</u>`, nombre_rol)` |
| 2 | `cedula → nombre_abogado, especialidad` | `n_abogado(`<u>cedula</u>`, nombre_abogado, especialidad)` |
| 3 | `id_juzgado → nombre_juzgado, alcaldia` | `n_juzgado(`<u>id_juzgado</u>`, nombre_juzgado, alcaldia)` |
| 4 | `id_asunto → num_expediente, id_juzgado` | `n_asunto(`<u>id_asunto</u>`, num_expediente, id_juzgado)` |
| 5 | lo que queda | `n_audiencia(`<u>id_audiencia</u>`, id_asunto, cedula, id_rol, fecha, hora, sala)` |

**BCNF:** cada tabla tiene como único determinante a su clave → BCNF. Coincide con las tablas reales del esquema (comprobado: 0 diferencias).

**Reunión sin pérdida** (prueba de los atributos comunes): `n_audiencia ⋈ n_rol` comparte `id_rol` (clave de `n_rol`); `⋈ n_abogado` comparte `cedula` (clave de `n_abogado`); `⋈ n_asunto` comparte `id_asunto` (clave); `n_asunto ⋈ n_juzgado` comparte `id_juzgado` (clave). En cada reunión el atributo común es clave de uno de los dos lados → sin pérdida. **Comprobación con datos:** reconstruir la plana con las cinco tablas y compararla con `EXCEPT` en ambos sentidos da **0 y 0** filas de diferencia y el mismo número de filas (397).
**Preservación de dependencias:** las cinco dependencias de F quedan, cada una, dentro de una sola tabla (su determinante es la clave de esa tabla) → se preservan todas.

### Migración que conserva los datos

`demo-descomposicion.sql` crea la plana desde las tablas reales y **mueve los renglones** a las tablas nuevas con `INSERT ... SELECT DISTINCT` (nada se captura a mano). Corre sobre la base ya poblada, en el esquema `norm`, por lo que no altera las tablas del despacho. Las claves primarias y foráneas de las tablas nuevas se declaran **después** de llenarlas: si una dependencia no se cumpliera en los datos, esas claves fallarían (no fallaron).

Si en una base real la descomposición debiera aplicarse a una tabla existente, la secuencia es: `CREATE TABLE` nuevas → `INSERT ... SELECT DISTINCT` → verificar con `EXCEPT` → `ALTER TABLE ... DROP COLUMN` de las columnas movidas → agregar las claves foráneas, todo dentro de una transacción y en una migración numerada.

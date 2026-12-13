# Ficha · Proyecto propio · Gestión de asuntos de un despacho jurídico (CDMX)

Convención: `{R}` = `https://github.com/USUARIO/REPO/blob/v1.0-final`.

## 1. Idea, problema y alcance
- **Problema:** un despacho pequeño de materia civil y familiar lleva sus expedientes en hojas sueltas: se pierden términos procesales, se empalman audiencias y no se sabe quién lleva qué asunto.
- **A quién sirve:** a las personas abogadas y a la persona que coordina el despacho.
- **Alcance:** juzgados, abogados, partes (personas físicas y morales), asuntos (juicio civil o familiar), intervención de las partes, participación de abogados con un rol, actuaciones, términos y audiencias. **Fuera de alcance:** honorarios y facturación, documentos digitalizados, usuarios y roles de la aplicación más allá de la contraseña de acceso.
- **Datos:** sintéticos (260 asuntos, 400 partes, 1,623 actuaciones, 397 audiencias; semilla fija). Motivo en `{R}/docs/fuente.md`.

## 2. Modelos ER y EER
- ER (notación de Chen): `img/er-despacho-chen.svg` (editable: `img/er-despacho-chen.drawio`).
- EER: especialización de **Parte** en Persona física / Persona moral y de **Asunto** en Juicio civil / Juicio familiar. [COMPLETAR: enlace o imagen del EER de la Práctica 2 si es distinto del ER anterior].
- Capturas: `evidencias-capturas/parcial1/` (ER, EER, relacional, landing).

## 3. Conversión del EER al modelo relacional
Modelo relacional legible: `img/diagrama-relacional.png` (fuente `img/diagrama-relacional.mmd`). DDL ejecutado: `{R}/db/migrations/001-esquema.sql` más `002`…`006` (dominios, reglas, procedimientos, vistas, permisos).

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

Pruebas: `{R}/tests/02-referencial.sql`, `{R}/docs/pruebas-referenciales.md`.

## 4. Aplicación pública y arquitectura
- Aplicación Flask (3.1.3) + gunicorn 23 sobre PostgreSQL 16; formulario de registro en `/registro` que llama al procedimiento `registrar_asunto`; listado y detalle de asuntos; registro de actuaciones y cierre de asunto. Acceso con HTTP Basic y token CSRF.
- Diagrama de arquitectura (despliegue real): `img/arquitectura.png`. Navegador → túnel ngrok (HTTPS, único punto de entrada) → contenedor `web` (Flask/gunicorn) → contenedor `db` (PostgreSQL 16, red privada de Docker, no expuesto a Internet).
- URL pública usada en la prueba: [COMPLETAR; la URL de ngrok cambia en cada ejecución, anota la de tu prueba].
- Prueba de registro desde fuera de la red local y `SELECT` por la misma clave: [COMPLETAR capturas]. Equivalente automático (sin red pública): `{R}/tests/09-app.py` (registro OK, CURP inválida rechazada, falta de CSRF → 400, sin credenciales → 401).

## 5. Versión final y cómo reproducirla
Etiqueta de la entrega: `v1.0-final` [COMPLETAR tras crearla: `git tag v1.0-final && git push --tags`].
```bash
git clone https://github.com/USUARIO/REPO && cd REPO && git checkout v1.0-final
cp .env.example .env            # cambia WEB_PASSWORD y SECRET_KEY antes de exponer algo
docker compose run --build --rm pruebas   # 23 pasos; termina con "TODO BIEN: 23 pasos sin errores"
docker compose up --build                 # http://localhost:8000
docker compose --profile publico up --build   # además, túnel ngrok (requiere NGROK_AUTHTOKEN en .env)
```
Cinco capturas de la versión final (en `evidencias-capturas/parcial3/`): (1) acceso público por la URL de ngrok; (2) formulario de registro completado y confirmación; (3) el asunto guardado visto con `SELECT` por su clave en pgAdmin/psql; (4) otra función (registrar actuación o cerrar asunto, que dispara la bitácora); (5) una validación: CURP inválida o fecha de audiencia en día inhábil rechazada.

## 6. Modelos finales
El esquema se corrigió durante el semestre (restricciones de dominio, disparadores, bitácora). El modelo relacional de `img/diagrama-relacional.png` corresponde a `001-esquema.sql`; las tablas agregadas después (`bitacora_asunto`) y la columna derivada `total_actuaciones` están en `003-reglas-disparadores.sql`. [COMPLETAR: si actualizaste el diagrama, reemplaza la imagen y su `.mmd` y anótalo aquí.] Editable: `img/diagrama-relacional.mmd`, `img/er-despacho-chen.drawio`.

## 7. Prácticas aplicables y actividades adicionales
| Práctica | Evidencia |
|---|---|
| 4–5 (dominios, referencial) | `{R}/docs/dominios.md`, `{R}/docs/referencias.md`, `{R}/evidencias/01-dominios.txt`, `02-referencial.txt` |
| 6–8 (consultas, álgebra, normalización) | `{R}/consultas.md`, `{R}/algebra/algebra.md`, `{R}/calculo/calculo-relacional.md`, `{R}/normalizacion/normalizacion.md` |
| 9–11 (disparadores, procedimientos, vistas, permisos, transacciones, rendimiento) | `{R}/docs/disparadores-y-procedimientos.md`, `{R}/docs/vistas-y-recreacion.md`, `{R}/docs/permisos.md`, `{R}/evidencias/07-transacciones.txt`, `08-rendimiento.txt`, `08b-copy-vs-insert.txt` |
| Portabilidad a un segundo gestor (SQLite) | `{R}/portabilidad/portabilidad.md` |
| Actividades adicionales | Ninguna de inyección SQL ni cubo de datos [COMPLETAR si las hiciste]. La aplicación usa consultas parametrizadas (`psycopg2`) y llama a procedimientos. |
| Práctica 12 / `universidad_avanzada` | [COMPLETAR o indicar que no se trabajó] |

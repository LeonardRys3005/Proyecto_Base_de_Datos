# Práctica 4 · Ejercicio 1.6 y Práctica 9-12 · 4.4 · Usuarios y permisos

Migración: `db/migrations/006-roles-y-permisos.sql`. Prueba con conexiones reales de cada rol: `tests/05-permisos.sh` (salida: `evidencias/05-permisos.txt`). Las contraseñas llegan por variables de entorno (`.env`, que no se sube; el repositorio solo trae `.env.example` con valores de prueba).

## Los tres roles

| Rol | Para qué existe | Qué puede hacer |
|---|---|---|
| `despacho_admin` | Dueño de los objetos; aplica migraciones y mantenimiento. | Todo. |
| `despacho_app` | Lo usan la **aplicación web** y el **script de carga**. | Leer todas las tablas; `INSERT`/`UPDATE` en las tablas de datos (la carga masiva lo necesita); **nunca `DELETE`**, nunca DDL; el alta de asuntos, las actuaciones y los cierres los hace llamando a los procedimientos `SECURITY DEFINER`. |
| `despacho_consulta` | Reportes de solo lectura. | Leer catálogos (`juzgado`, `abogado`, `rol`) y las vistas; **no ve datos personales** (`parte`, `persona_*`, montos). |

El script de carga (`db/poblar/poblar.sh`) se conecta como `despacho_app`, no como administrador.

## Una operación permitida y una negada por rol (salida real)

| Rol | Permitida | Negada y mensaje |
|---|---|---|
| `despacho_app` | leer asuntos; actualizar un juzgado; ejecutar `registrar_actuacion` | `DELETE FROM asunto` → `permission denied for table asunto`; `DROP TABLE juzgado` → `must be owner of table juzgado` |
| `despacho_consulta` | leer `v_asunto_resumen`; leer `juzgado` | `SELECT * FROM parte` → `permission denied for table parte`; `UPDATE juzgado` → `permission denied for table juzgado`; `CALL cerrar_asunto(...)` → `permission denied for procedure cerrar_asunto` |
| `despacho_admin` | leer cualquier tabla; modificar datos | — |

## REVOKE

```sql
REVOKE UPDATE ON juzgado FROM despacho_app;
-- como despacho_app: UPDATE juzgado SET ... → ERROR: permission denied for table juzgado
GRANT UPDATE ON juzgado TO despacho_app;      -- vuelve a funcionar
```

## Matriz de permisos

S = SELECT, I = INSERT, U = UPDATE, D = DELETE, `-` = ninguno. Se genera desde el catálogo (`permisos/matriz.md`) en cada corrida; esta es la de la última:

| Objeto | despacho_admin | despacho_app | despacho_consulta |
|---|---|---|---|
| v_agenda_audiencias | SIUD | S | S |
| v_asunto_resumen | SIUD | S | S |
| v_asuntos_activos | SIUD | S | S |
| v_terminos_pendientes | SIUD | S | S |
| abogado | SIUD | SIU | S |
| actuacion | SIUD | SIU | - |
| asunto | SIUD | SIU | - |
| audiencia | SIUD | SIU | - |
| bitacora_asunto | SIUD | S | - |
| correo_parte | SIUD | SIU | - |
| intervencion | SIUD | SIU | - |
| juicio_civil | SIUD | SIU | - |
| juicio_familiar | SIUD | SIU | - |
| juzgado | SIUD | SIU | S |
| parte | SIUD | SIU | - |
| participacion | SIUD | SIU | - |
| persona_fisica | SIUD | SIU | - |
| persona_moral | SIUD | SIU | - |
| rol | SIUD | SIU | S |
| telefono_parte | SIUD | SIU | - |
| termino | SIUD | SIU | - |

## SECURITY DEFINER y EXECUTE (ejercicio 4.4)

Los tres procedimientos (`registrar_asunto`, `registrar_actuacion`, `cerrar_asunto`) son `SECURITY DEFINER`, con `SET search_path = public, pg_temp` (para que nadie suplante objetos con un esquema propio) y `REVOKE ALL ... FROM PUBLIC`; solo `despacho_app` tiene `EXECUTE`. Las dos funciones de disparador que escriben en tablas que la aplicación no controla (`fn_bitacora_estado`, `fn_total_actuaciones`) también son `SECURITY DEFINER`.

Prueba (`tests/04-procedimientos.sql`): como `despacho_app`, `DELETE FROM actuacion` falla con `permission denied for table actuacion`, pero `CALL registrar_actuacion(...)` funciona y deja el dato.

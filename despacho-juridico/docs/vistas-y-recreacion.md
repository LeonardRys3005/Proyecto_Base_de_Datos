# Práctica 9-12 · Parte 2 · Crear y editar la base

## 2.1 Script que borra y recrea toda la base

`db/recrear-base.sh`: `DROP DATABASE IF EXISTS ... WITH (FORCE)`, `CREATE DATABASE`, migraciones `001` a `006` en orden y carga con `poblar.sh`. Es **repetible**: `evidencias/recrear-1.txt` y `evidencias/recrear-2.txt` son dos corridas seguidas, ambas con código de salida 0 y las mismas cuentas. Los roles (que viven a nivel del servidor, no de la base) se crean si no existen y se les actualiza la contraseña. Las contraseñas vienen del entorno.

## 2.2 Tres vistas (`db/migrations/005-vistas.sql`, prueba `tests/06-vistas.sql`)

| Vista | Propósito | Qué demuestra la prueba |
|---|---|---|
| `v_agenda_audiencias` | **Reporte**: agenda con nombres en lugar de claves (une 5 tablas) | muestra las 5 audiencias a partir del 14-dic-2026; `UPDATE` sobre ella → `cannot update view "v_agenda_audiencias"` (vista no actualizable porque tiene reuniones) |
| `v_asunto_resumen` | **Seguridad**: asuntos sin partes ni montos; es lo único de los asuntos que ve `despacho_consulta` | como `despacho_consulta`: la vista responde; `SELECT * FROM parte` y `SELECT monto_reclamado FROM juicio_civil` → `permission denied` |
| `v_asuntos_activos` | **Actualizable**: asuntos activos, con `WITH CHECK OPTION` | `UPDATE` e `INSERT` a través de la vista funcionan y llegan a `asunto`; pasar un renglón a `concluido` por la vista → `new row violates check option for view "v_asuntos_activos"` |

Además `v_terminos_pendientes` (reporte para la aplicación) clasifica con `CASE` en vencido, urgente y en tiempo.

## 2.3 Segundo gestor

Ver `../portabilidad/portabilidad.md` (SQLite).

## 2.4 Operación en lote con transacción

Ver `edicion-de-valores.md` (caso 4: varias tablas, `SAVEPOINT`, reversión parcial y `COMMIT`; caso 5: transacción que falla a la mitad).

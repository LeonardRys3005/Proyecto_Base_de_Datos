# Práctica 9-12 · Parte 4 · Disparadores y procedimientos del despacho

Código: `db/migrations/003-reglas-disparadores.sql` y `004-procedimientos.sql`. Pruebas: `tests/03-disparadores.sql`, `tests/04-procedimientos.sql` (salidas en `evidencias/`).

## 4.2 Cuatro disparadores

| # | Disparador | Momento | Regla del despacho | Prueba (resultado real) |
|---|---|---|---|---|
| 1 | `trg_termino_fecha` | BEFORE INSERT/UPDATE en `termino` | **Rechaza**: un término no puede vencer antes que la actuación que lo origina | vencimiento 2023-04-01 con actuación del 2023-04-02 → `ERROR [23514] El término vence el 2023-04-01 y la actuación que lo origina es del 2023-04-02`; con +5 días, se acepta |
| 2 | `trg_audiencia_habil` | BEFORE INSERT/UPDATE en `audiencia` | **Rechaza**: no hay audiencias en fin de semana | sábado 2027-01-02 → `No se programan audiencias en fin de semana`; lunes 2027-01-04 → se acepta |
| 3 | `trg_asunto_bitacora` | AFTER UPDATE OF estado en `asunto` | **Auditoría**: todo cambio de estado deja quién, cuándo, de qué a qué | activo→suspendido y suspendido→activo dejan 2 renglones; actualizar al mismo valor **no** deja nada (cláusula `WHEN`) |
| 4 | `trg_actuacion_total` | AFTER INSERT/DELETE en `actuacion` | **Dato derivado**: `asunto.total_actuaciones` | 8 → 9 al insertar → 8 al borrar; desajustes globales = 0 |

El derivado (4) es una **redundancia deliberada** (anomalía de actualización si alguien lo cambia a mano). Se justifica porque la lista de asuntos lo muestra constantemente y contarlo cada vez cuesta; el `CHECK (total_actuaciones >= 0)` y la prueba de consistencia global lo vigilan.

### Explicación del disparador 1, con mis palabras (borrador para que lo adaptes)

Cuando alguien intenta guardar un término, PostgreSQL ejecuta antes (BEFORE) la función `fn_termino_fecha`. La función busca la fecha de la actuación a la que pertenece el término y la compara con la fecha de vencimiento nueva; si el vencimiento es anterior, lanza una excepción con el código de violación de CHECK y la fila nunca se escribe. Se necesita un disparador y no un `CHECK` porque la regla compara dos tablas (`termino` y `actuacion`), y un `CHECK` solo puede ver la fila que se está insertando. Es BEFORE porque queremos impedir el dato, no corregirlo después.

## 4.3 Procedimientos

| Procedimiento | Qué hace | Validaciones | Atomicidad |
|---|---|---|---|
| `registrar_asunto(...)` | Alta de asunto + juicio civil o familiar + cliente (reutiliza si ya existe su CURP/RFC) + teléfono + intervención + abogado Responsable | materia válida, abogado existente, tipo de persona válido; el resto lo validan los CHECK | una sola transacción: con CURP inválida falla **después** de insertar el asunto y aun así `la_base_quedo_como_estaba = t` |
| `registrar_actuacion(...)` | Numera la actuación, la inserta y opcionalmente crea su término | asunto existe y está **activo**; días de término positivos | si el término falla, tampoco queda la actuación |
| `cerrar_asunto(...)` | Pasa a concluido/archivado | estado final válido; **sin términos sin cumplir** | el UPDATE dispara la bitácora |

Resultados reales: asunto concluido → `El asunto 2 está concluido y no admite actuaciones`; términos pendientes → `El asunto 3 tiene 2 término(s) sin cumplir`; cierre válido → el asunto pasa a `concluido` y la bitácora registra `activo → concluido`.

## 4.4 SECURITY DEFINER y EXECUTE

Ver `permisos.md`. Resumen: `REVOKE ALL ... FROM PUBLIC`, `GRANT EXECUTE` solo a `despacho_app`, y `despacho_consulta` recibe `permission denied for procedure cerrar_asunto`.

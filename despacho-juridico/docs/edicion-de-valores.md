# Práctica 5 (2.4) y Práctica 9-12 (2.4) · Edición de valores y transacciones

Script: `tests/07-transacciones.sql`, que **hace COMMIT**, por eso `tests/correr-todo.sh` lo corre sobre una copia (`despacho_pruebas`). Salida: `evidencias/07-transacciones.txt`.

| # | Situación del despacho | Sentencia | Resultado real |
|---|---|---|---|
| 1 | Toda actuación tipo *sentencia* debe tener un término de 15 días para apelar | `INSERT INTO termino ... SELECT ... FROM actuacion WHERE tipo='sentencia' AND NOT EXISTS (...)` | términos: 818 → 907 |
| 1b | Alta de un abogado que ya puede existir | `INSERT ... ON CONFLICT (cedula) DO UPDATE SET especialidad = EXCLUDED.especialidad` (dos veces) | la 2.ª vez actualiza la especialidad y conserva el nombre |
| 2 | Asuntos activos viejos y sin movimiento pasan a suspendido | `UPDATE asunto a SET estado='suspendido' WHERE ... AND NOT EXISTS (actuaciones recientes)` | activos 145 → 140, suspendidos 25 → 30 (y la bitácora lo registró) |
| 2b | Clasificar la prioridad de los términos | `UPDATE termino SET prioridad = CASE WHEN cumplido THEN 'cerrado' WHEN ... < fecha THEN 'vencido' ... END` | cerrado 657, vencido 213, urgente 19, normal 18 |
| 3 | Limpiar términos cumplidos de asuntos archivados | `DELETE FROM termino t WHERE t.cumplido AND t.id_asunto IN (SELECT ... estado='archivado')` | 907 → 848 |
| 3b | «Eliminar» un asunto concluido | borrado lógico: `UPDATE asunto SET estado='archivado'` | conserva sus 4 actuaciones |
| 4 | Suspender un asunto y agregarle un abogado de apoyo, con un paso que se descarta | `BEGIN; UPDATE; SAVEPOINT; INSERT; ROLLBACK TO SAVEPOINT; INSERT; COMMIT;` | el asunto queda suspendido, hay 1 apoyo nuevo, la actuación descartada no existe (0) y la bitácora tiene 1 renglón |
| 5 | Transacción que falla a la mitad | `UPDATE asunto ... ; INSERT audiencia en sábado;` → el disparador rechaza | `ERROR: No se programan audiencias en fin de semana (2027-01-02)`; `el_asunto_conserva_su_estado = t`, `audiencias_intactas = t` |

## ¿Borrado lógico o real?

- **Lógico** (`estado = 'archivado'`): conviene casi siempre en un despacho: la historia del expediente (actuaciones, términos, audiencias) es evidencia y obligación profesional. Se conserva todo y se puede revertir.
- **Real** (`DELETE`): solo para datos capturados por error. Con las acciones referenciales del ejercicio 2.2, borrar un asunto **arrastra en cascada** sus actuaciones, términos, audiencias, participaciones e intervenciones (prueba en `pruebas-referenciales.md`: 1+2+2+6+3 filas desaparecen) y no se puede deshacer fuera de una transacción. Además, los `RESTRICT` impiden borrar juzgados, abogados y partes con historia.

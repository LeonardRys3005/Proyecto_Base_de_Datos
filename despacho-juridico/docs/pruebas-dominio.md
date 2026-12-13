# Práctica 4 · Ejercicio 1.5 · Pruebas de restricciones de dominio

Script: `tests/01-dominios.sql`. Salida completa y reciente: `evidencias/01-dominios.txt`. Cada caso intenta violar una regla y el script **falla si el gestor no la rechaza** (o la rechaza con otro error).

| # | Operación intentada | Esperado | Mensaje real del gestor | Regla que protege |
|---|---|---|---|---|
| 1 | `INSERT INTO abogado (cedula, nombre) VALUES ('9999991', NULL)` | `23502` NOT NULL | `null value in column "nombre" of relation "abogado" violates not-null constraint` | Un abogado siempre tiene nombre |
| 2 | `INSERT INTO asunto (id_juzgado, num_expediente, materia) VALUES (1, 'PRUEBA-DEFAULT/2026', 'civil')` | Acepta con `estado='activo'` y fecha de hoy | `estado = activo`, `fecha_es_hoy = t` | Un asunto nuevo nace activo y con la fecha de registro |
| 3 | Insertar una cédula ya existente | `23505` UNIQUE | `duplicate key value violates unique constraint "pk_abogado"` | La cédula identifica a un solo abogado |
| 4 | Insertar un asunto con (juzgado, expediente) ya existente | `23505` UNIQUE compuesta | `... violates unique constraint "uq_asunto_expediente"` | Un número de expediente es único en su juzgado |
| 5 | `UPDATE juicio_civil SET monto_reclamado = 0` | `23514` CHECK de rango | `... violates check constraint "ck_juicio_civil_monto"` | Si hay monto reclamado, es positivo |
| 6 | `UPDATE persona_fisica SET curp = 'ABC123'` | `23514` CHECK de formato | `... violates check constraint "ck_persona_fisica_curp"` | La CURP tiene el formato oficial |
| 7 | `UPDATE asunto SET estado = 'perdido'` | `23514` CHECK de lista | `... violates check constraint "ck_asunto_estado"` | El estado pertenece al catálogo |
| 8 | Insertar una parte con calle pero sin colonia ni CP | `23514` CHECK entre columnas | `... violates check constraint "ck_parte_domicilio_completo"` | El domicilio va completo o no va |
| 9 | `UPDATE audiencia SET hora = '23:00'` | `23514` CHECK de rango | `... violates check constraint "ck_audiencia_hora"` | Los juzgados atienden de 8:00 a 18:00 |
| 10 | Insertar el correo `sin-arroba.mx` | `23514` CHECK de formato | `... violates check constraint "ck_correo_parte"` | El correo tiene arroba y dominio |
| 11 | `UPDATE actuacion SET tipo = 'chisme'` | `23514` CHECK de lista | `... violates check constraint "ck_actuacion_tipo"` | El tipo de actuación es de un catálogo cerrado |

Se cubren NOT NULL, DEFAULT, UNIQUE simple y compuesta, y CHECK de rango, formato, lista y **entre columnas** (los diez casos que pide el ejercicio, más uno).

## Lo que rechazaron las restricciones al cargar

Con datos sintéticos que el generador construye respetando las reglas, la carga no rechazó ninguna fila (`evidencias/recrear-1.txt`: todas las tablas con `insertadas = leídas`). Durante el desarrollo del generador sí hubo rechazos que se corrigieron **en el dato**, no en la restricción: por ejemplo, audiencias en sábado (las rechaza el disparador) y términos con vencimiento anterior a su actuación. Con un conjunto real habría que decidir caso por caso si el error está en el dato o en la regla.

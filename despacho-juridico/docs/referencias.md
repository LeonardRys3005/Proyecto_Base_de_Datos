# Práctica 5 · Claves foráneas y acciones referenciales

Generado desde el catálogo (`python3 tests/generar_docs_esquema.py`). Las pruebas de cada acción con datos reales están en `evidencias/02-referencial.txt` y se explican en `pruebas-referenciales.md`.

## 2.1 y 2.2 Una fila por clave foránea

| Restricción | Relación del modelo EER | Hija (columnas) | Padre (columnas) | ¿Admite NULL? | ON DELETE | ON UPDATE | Por qué |
|---|---|---|---|---|---|---|---|
| `fk_actuacion_asunto` | Asunto tiene Actuación (entidad débil) | actuacion (id_asunto) | asunto (id_asunto) | no | CASCADE | CASCADE | CASCADE: una actuación no tiene sentido sin su expediente. |
| `fk_asunto_juzgado` | Juzgado conoce Asunto (1:N) | asunto (id_juzgado) | juzgado (id_juzgado) | no | RESTRICT | CASCADE | RESTRICT: un juzgado con expedientes no puede desaparecer; ON UPDATE CASCADE por si cambia su clave. |
| `fk_audiencia_asunto` | Asunto programa Audiencia (1:N) | audiencia (id_asunto) | asunto (id_asunto) | no | CASCADE | CASCADE | CASCADE: sin expediente no hay audiencia que atender. |
| `fk_audiencia_participacion` | Audiencia la atiende quien participa (agregación) | audiencia (id_asunto, cedula, id_rol) | participacion (id_asunto, cedula, id_rol) | no | NO ACTION | CASCADE | NO ACTION: se rechaza quitar a un abogado de un asunto si aún tiene audiencias; se evalúa al final de la sentencia para que borrar el asunto completo sí funcione. |
| `fk_correo_parte_parte` | Parte tiene Correo (atributo multivaluado) | correo_parte (id_parte) | parte (id_parte) | no | CASCADE | CASCADE | CASCADE: el correo es parte de la persona. |
| `fk_intervencion_asunto` | Parte interviene en Asunto (N:M), lado asunto | intervencion (id_asunto) | asunto (id_asunto) | no | CASCADE | CASCADE | CASCADE: la intervención es una fila de la relación N:M. |
| `fk_intervencion_parte` | Parte interviene en Asunto (N:M), lado parte | intervencion (id_parte) | parte (id_parte) | no | RESTRICT | CASCADE | RESTRICT: no se borra a una persona que figura en un expediente (historia jurídica). |
| `fk_juicio_civil_asunto` | Asunto → Juicio civil (jerarquía) | juicio_civil (id_asunto, materia) | asunto (id_asunto, materia) | no | CASCADE | CASCADE | CASCADE: el subtipo no vive sin su supertipo. |
| `fk_juicio_familiar_asunto` | Asunto → Juicio familiar (jerarquía) | juicio_familiar (id_asunto, materia) | asunto (id_asunto, materia) | no | CASCADE | CASCADE | CASCADE: el subtipo no vive sin su supertipo. |
| `fk_participacion_abogado` | Abogado participa (ternaria), lado abogado | participacion (cedula) | abogado (cedula) | no | RESTRICT | CASCADE | RESTRICT: un abogado con asuntos no se borra; se le da de baja lógica. |
| `fk_participacion_asunto` | Abogado participa (ternaria), lado asunto | participacion (id_asunto) | asunto (id_asunto) | no | CASCADE | CASCADE | CASCADE: la participación es una fila de la relación. |
| `fk_participacion_rol` | Abogado participa (ternaria), lado rol | participacion (id_rol) | rol (id_rol) | no | RESTRICT | CASCADE | RESTRICT: no se borra un rol en uso. |
| `fk_persona_fisica_parte` | Parte → Persona física (jerarquía) | persona_fisica (id_parte, tipo_persona) | parte (id_parte, tipo_persona) | no | CASCADE | CASCADE | CASCADE: el subtipo no vive sin su supertipo. |
| `fk_persona_moral_parte` | Parte → Persona moral (jerarquía) | persona_moral (id_parte, tipo_persona) | parte (id_parte, tipo_persona) | no | CASCADE | CASCADE | CASCADE: el subtipo no vive sin su supertipo. |
| `fk_telefono_parte_parte` | Parte tiene Teléfono (atributo multivaluado) | telefono_parte (id_parte) | parte (id_parte) | no | CASCADE | CASCADE | CASCADE: el teléfono es parte de la persona. |
| `fk_termino_actuacion` | Actuación genera Término (entidad débil) | termino (id_asunto, no_actuacion) | actuacion (id_asunto, no_actuacion) | no | CASCADE | CASCADE | CASCADE: un término no existe sin la actuación que lo origina. |

Todas las claves foráneas son `NOT NULL`: en cada relación la cardinalidad mínima del lado «muchos» es 1. Todas las relaciones del modelo EER quedaron como clave foránea; la relación *Parte interviene en Asunto* y la ternaria *Abogado participa* se implementaron como tablas propias (reglas R5 y R7 de la Práctica 3).

No se usó `SET NULL` ni `SET DEFAULT`: en este dominio no existe una relación opcional cuyo hijo deba sobrevivir sin padre, ni un valor por omisión que tenga sentido (un asunto sin juzgado o una participación sin abogado serían datos inválidos).

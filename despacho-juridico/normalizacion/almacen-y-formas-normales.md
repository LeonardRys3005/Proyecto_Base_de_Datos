# Prácticas 6-8 · Ejercicio 1.4 · El almacén asignado frente a las formas normales

Almacén de consumo de agua de la CDMX (esquema en estrella): `fact_consumo_agua`, `fact_clima` y tres dimensiones. Esquema consultado directamente en la base cargada.

| Tabla | Clave | Dependencias | Forma normal | Dependencia transitiva que conserva |
|---|---|---|---|---|
| `dim_tiempo(id_tiempo, fecha, anio, mes, dia, bimestre)` | `id_tiempo` (y `fecha`, única) | `fecha → anio, mes, dia`; **`mes → bimestre`** | **2FN** (no 3FN) | `id_tiempo → mes → bimestre`: el bimestre se deduce del mes. Comprobado en los datos: ningún mes tiene más de un bimestre. |
| `dim_ubicacion(id_ubicacion, alcaldia, colonia, latitud, longitud)` | `id_ubicacion` | `id_ubicacion → alcaldia, colonia, latitud, longitud` | **BCNF en el modelo declarado** | Ninguna declarada. Atención: `colonia → alcaldia` **no** se cumple (54 nombres de colonia aparecen en más de una alcaldía), así que no se puede normalizar a «alcaldía ← colonia» usando el nombre; haría falta una clave de colonia. |
| `dim_indice_des(id_indice_des, indice_des)` | `id_indice_des` | solo la clave | **BCNF** | Ninguna. Es una dimensión de 4 valores. |

## Qué gana el almacén al conservar la transitiva

- **Consultas más simples y rápidas.** Para agrupar por bimestre, año o alcaldía basta una reunión entre el hecho y **una** dimensión (la estrella). Normalizado en copo de nieve (`bimestre` en su propia tabla, `alcaldia` en otra), cada agrupación pide una reunión más.
- **Lectura sobre escritura.** El almacén se carga en lote y se consulta mucho; casi no se actualiza, así que las anomalías de actualización que la normalización evita casi no ocurren.
- **Lo que se paga:** repetición (`'CUAUHTEMOC'` en cientos de colonias) y el riesgo de inconsistencia si alguien edita a mano (`mes = 3` con `bimestre = 1`).

## Cuándo conviene desnormalizar y qué vigilar en el proyecto propio

Conviene desnormalizar cuando el patrón de uso es de **mucha lectura, poca escritura y agregaciones repetidas** (reportes, tableros), y cuando el costo de la reunión se nota. En mi proyecto del despacho ya hay una desnormalización deliberada, `asunto.total_actuaciones`. Si se hace más, hay que vigilar tres cosas: (1) que **una sola vía** escriba el dato derivado (aquí, el disparador, nunca la aplicación ni a mano); (2) una **prueba de consistencia** que compare el derivado con el cálculo real y falle si difieren (aquí, `desajustes = 0` en `tests/03-disparadores.sql`); y (3) que la redundancia se **documente** como decisión, no como descuido. Un sistema transaccional como el despacho (muchas escrituras: actuaciones y términos nuevos cada día) debería mantenerse en BCNF y desnormalizar solo lo mínimo.

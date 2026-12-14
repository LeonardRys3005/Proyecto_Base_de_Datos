# Levantamiento del proyecto asignado: Consumo de agua en la CDMX

> Plantilla. Todo lo marcado con **[COMPLETAR]** debe llenarse con lo que pase en TU equipo.
> No copies los resultados esperados: pega los tuyos y anota cualquier error real.

## 1. Datos del proyecto
- Proyecto: Almacén dimensional de consumo de agua de la CDMX (datos abiertos de SACMEX)
- Repositorio original: https://github.com/gabrielhuav/Data_Warehouse_IJCOPI
- Dirección de mi fork: **[COMPLETAR: https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI]**
- Confirmación (commit) con la que lo puse en funcionamiento: **[COMPLETAR: salida de `git rev-parse HEAD`]**
- Artículo de referencia: Velázquez Arrieta et al. (en prensa)

## 2. Requisitos
- Windows **[COMPLETAR versión]**, Docker Desktop **[COMPLETAR: `docker --version`]**, Git **[COMPLETAR: `git --version`]**
- Imagen base: `postgres:16` (la descarga Docker al construir)
- Puerto del anfitrión: 5433 (ver paso 3)
- Python solo hace falta para los scripts opcionales de la raíz; el almacén base `warehouse/` no lo necesita.

## 3. Pasos exactos (en el orden en que los ejecuté)
1. Hice fork en GitHub del repositorio original.
2. Clonar el fork (en una carpeta DISTINTA a la del repositorio del equipo):
   ```
   git clone https://github.com/LeonardRys3005/Data_Warehouse_IJCOPI.git
   cd Data_Warehouse_IJCOPI
   git rev-parse HEAD
   ```
3. **Liberar el puerto 5433.** El `compose.yml` del proyecto publica el puerto 5433, el mismo que usa el contenedor de mi proyecto propio. Detuve el mío con `docker compose stop` (en su carpeta) antes de continuar.
   **[COMPLETAR si te pasó otra cosa]**
4. Construir y levantar el almacén:
   ```
   cd warehouse
   docker compose up -d --build
   ```
5. Revisar que arrancó y que el ETL corrió:
   ```
   docker ps
   docker logs data_warehouse_cdmx 2>&1 | findstr /i "NOTICE COPY INSERT ERROR"
   ```
   Se espera ver `COPY 71102`, `COPY 4344`, `INSERT 0 1553`, `INSERT 0 4`, `INSERT 0 181`, `2_geo: 1553 ubicaciones con coordenada, 27030 pares adyacentes`, `INSERT 0 70886` y `INSERT 0 181`.
   > El ETL tarda unos segundos: si `psql` dice que la base no existe o rechaza la conexión, espera a que el log diga que el servidor está listo para aceptar conexiones.
6. Conectarse a la base:
   ```
   docker exec -it data_warehouse_cdmx psql -U postgres -d data_warehouse
   ```
7. Verificar tablas y conteos:
   ```
   \dt
   SELECT COUNT(*) FROM fact_consumo_agua;   -- se espera 70886
   SELECT COUNT(*) FROM fact_clima;          -- se espera 181
   SELECT COUNT(*) FROM dim_ubicacion;       -- se espera 1553
   ```
8. Consulta directa sobre la base (ejercicio 2.4): consumo y clima por bimestre.
   ```
   docker exec -it data_warehouse_cdmx psql -U postgres -d data_warehouse -f /docker-entrypoint-initdb.d/consulta.sql
   ```
   (En la imagen el archivo queda en `/docker-entrypoint-initdb.d/consulta.sql`; el README del proyecto dice `scripts/consulta.sql`, que no existe en el contenedor. Si te da error de archivo, es esa diferencia.)
   Resultado que obtuve: **[COMPLETAR: pegar la tabla]**

## 4. Errores encontrados y cómo se resolvieron
| Paso | Mensaje de error | Causa | Solución |
|------|------------------|-------|----------|
| **[COMPLETAR]** | | | |

(Si no hubo errores, escribe "Ninguno" y explica cualquier diferencia respecto a esta guía.)

## 5. Evidencias (carpeta `evidencias/`)
- [ ] Captura de la terminal durante el arranque (`docker compose up` y el log del ETL)
- [ ] Captura de la aplicación funcionando en mi equipo (la base responde; opcional: abrir `index.html` de la raíz con un servidor local)
- [ ] Captura de la consulta con su resultado

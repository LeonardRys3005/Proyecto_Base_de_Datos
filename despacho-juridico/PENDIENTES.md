# Lo que falta y solo puedes hacer tú (o necesita material que no tengo)

## Antes de entregar
- [ ] **Poner tu nombre y grupo**: `docs/trabajo-individual.md`, portadas de las presentaciones (`[Tu nombre]`).
- [ ] **Repositorio en GitHub**: subir esta carpeta, reemplazar `TU_USUARIO/TU_REPO` en la insignia del `README.md` y confirmar que el workflow `CI` pasa en verde (Actions).
- [ ] **Correr `docker compose up --build` en tu máquina.** No pude ejecutar Docker en mi entorno: el compose está validado en sintaxis y todos los scripts se probaron con PostgreSQL 16 directo, pero el contenedor no se ha construido. Si algo falla, el mensaje de `pruebas` dice qué.
- [ ] **ngrok**: crear cuenta, copiar tu token a `.env` (`NGROK_AUTHTOKEN`), cambiar `WEB_PASSWORD` y correr con `--profile publico`. Desde mi entorno el host de ngrok está bloqueado, no pude probar el túnel.
- [ ] **Verificación en clon limpio** (otra persona, o tú en otra carpeta): llenar la línea del `README.md`.
- [ ] **Capturas de RelaX** (árbol y resultado) de las 13 expresiones de `algebra/algebra.md` y de las 3 del proyecto asignado → `evidencias/relax/`. Las expresiones están en `relax/consultas-relax.txt`; si RelaX rechaza la sintaxis de la división o de `rho`, ajusta con su ayuda.
- [ ] **Tomar tú mismo la decisión de las fuentes**: repetir una búsqueda de datos abiertos y anotar la fecha en `docs/fuente.md`.
- [ ] **Equivalencia de F con otro equipo** (`normalizacion.md`, 1.2.4): necesita a un compañero.
- [ ] **Ejercicio 2.6** (acción referencial): correr el bloque de `docs/trabajo-individual.md` y pegar tus conteos.
- [ ] **Hablar con el profesor** sobre las partes de equipo (Pull Request revisado por otro, commits de varios integrantes): trabajas solo.

## Proyecto asignado (tu fork)
- [ ] Fork de `gabrielhuav/Data_Warehouse_IJCOPI`, levantar el contenedor, llenar `asignado/levantamiento.md` (commit, errores reales, capturas de pgAdmin).
- [ ] Capturas de las 3 consultas y de las 3 analíticas ejecutadas en tu pgAdmin.
- [ ] Activar GitHub Pages en tu fork (landing del artículo) y anotar la URL.
- [ ] Elegir las 2 mejoras al artículo (hay propuestas en la presentación) y escribir tu incidencia resuelta.
- [ ] Confirmar la hipótesis del hallazgo de granularidad (`asignado/README.md`).

## Material que no tengo
- [ ] **`universidad_avanzada`** (Práctica 9-12, ejercicios 3.2 y 4.1: preguntas 21 a 40 y disparadores sobre `grupos.inscritos`): necesito el script de la base o el cuestionario de la Práctica 5.1. Con eso lo hago.
- [ ] Documentos de las Prácticas 1 a 3 que sigan sin PDF (exportar desde Claude Docs).

## Decisiones que tomé por ti (revísalas)
- Segundo gestor: **SQLite** (no necesita servidor). Si el profe exige uno cliente-servidor (MySQL/MariaDB), `portabilidad/` es la plantilla.
- Sin declaración de uso de IA en el README, como indicaste (el profesor dijo que era un error).
- Datos **sintéticos** (no existe conjunto público a nivel expediente).
- La aplicación web usa autenticación HTTP Basic con una contraseña de prueba; no es un sistema de usuarios.

## Tercer parcial (ver `portafolio/ENTREGA-checklist.md`)
- [ ] Llenar `[COMPLETAR]` en `portafolio/`, tomar capturas, etiqueta `v1.0-final`, fork del grupo, PR en inglés, URL en Classroom.
- [ ] Copiar `asignado/mejoras/` a tu fork del almacén (commit/etiqueta) y capturar M1-M3. Reconciliar con las mejoras que propusiste en el 2.º parcial.
- [ ] Video de YouTube con marcas de tiempo (pospuesto).

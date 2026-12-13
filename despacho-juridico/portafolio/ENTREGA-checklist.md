# Qué se sube y cómo (lista para seguir en orden)

## A. Antes de armar el PR (lo que solo puedes hacer tú)
1. En tu máquina: `docker compose run --build --rm pruebas` debe terminar con `TODO BIEN`. Si falla, pégame el mensaje.
2. Subir esta carpeta a tu propio repositorio (`USUARIO/REPO`), cambiar `TU_USUARIO/TU_REPO` en la insignia del README, esperar el check verde de Actions y crear la etiqueta: `git tag v1.0-final && git push --tags`.
3. Levantar con `docker compose --profile publico up --build` (token de ngrok en `.env`, **cambia `WEB_PASSWORD`**), abrir la URL desde el celular con datos móviles, registrar un asunto de prueba y verificarlo con un `SELECT` por su clave. Tomar las 5 capturas finales (lista en la ficha, §5). Después apaga el túnel.
4. Fork de `gabrielhuav/Data_Warehouse_IJCOPI`: copiar `asignado/mejoras/` (p. ej. a `warehouse/mejoras/`), hacer commit y etiqueta, ejecutar los 3 scripts en tu pgAdmin y capturar cada uno. Poner el enlace en la ficha asignada.
5. Capturas legibles por parcial en `evidencias-capturas/parcial1|2|3/` con un pie que diga qué comprueba cada una. Sin credenciales, tokens ni cadenas de conexión a la vista.
6. Llenar todos los `[COMPLETAR]` y `GRUPO`/`EQUIPO`/`USUARIO`/`REPO` (busca con `grep -rn "COMPLETAR\|GRUPO\|USUARIO" portafolio/`).

## B. Qué va dentro del PR
Fork de `gabrielhuav/DB-Coursework-2027-1` → rama de entrega (p. ej. `entrega-GRUPO-EQUIPO`) con **solo**:
```
proyectos/GRUPO/EQUIPO/
  README.md                       (portada, ya hecha)
  ficha-proyecto-propio.md        (ya hecha)
  ficha-proyecto-asignado.md      (ya hecha)
  img/                            (ER .drawio/.svg, relacional .png/.mmd, arquitectura .png/.mmd)
  evidencias-capturas/parcial1/ parcial2/ parcial3/    (tus capturas)
```
Usa la plantilla del portafolio que publicó el profesor (si su estructura difiere, adapta los nombres) y mira el ejemplo del repositorio de Android. El código completo vive en tu repositorio y se enlaza con la etiqueta `v1.0-final`; no lo copies al repo grupal salvo que te lo pidan.

## C. El Pull Request
- De la rama de tu fork hacia `main` de `gabrielhuav/DB-Coursework-2027-1`. **Uno solo** por equipo.
- Título y descripción **en inglés**: están listos en `PULL_REQUEST.md`.
- Revisa *Files changed*, atiende comentarios en la misma rama.

## D. Classroom
Pega la **URL del PR** en tu entrega personal de Classroom (cada integrante, aunque sea la misma liga).

## E. Después del merge
Comprobar que dice **Merged** y que desde `main` abren las dos fichas, los enlaces de los tres parciales y los videos.

## F. Pendiente por tu decisión: el video
YouTube, cualquier persona con el enlace, ≤15 min por proyecto. Agrega el enlace y las marcas de tiempo en el README y en el PR.

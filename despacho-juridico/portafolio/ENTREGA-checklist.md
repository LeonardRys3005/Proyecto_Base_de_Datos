# Qué se sube y cómo

La estructura sigue la plantilla del profesor (`plantillas/` del repositorio grupal): `README.md` del equipo + `propio/README.md` + `principal/README.md`, con imágenes en `docs/img/parcial-N/`. Los README están en inglés porque la plantilla lo está.

## 1. Antes de armar el PR
1. En tu máquina: `docker compose run --build --rm pruebas` → `TODO BIEN: 23 pasos sin errores`.
2. Sube el proyecto a tu repositorio, crea la etiqueta `v1.0-final` y publica GitHub Pages (Settings → Pages → `main` + `/docs`).
3. ngrok: levanta con `--profile publico`, prueba desde el celular y toma las capturas.
4. Fork del almacén: copia `principal/docs/mejoras/` a `warehouse/mejoras/`, abre los 3 issues (`principal/docs/issues-propuestas.md`), haz commit por mejora, (opcional) etiqueta `v1.0-mejoras`, ejecuta los scripts y captura.

## 2. Capturas (nombres exactos que usa la plantilla)
`propio/docs/img/parcial-1/`: `04-landing-publica.png` (01-03 ya están generadas desde tus diagramas).
`propio/docs/img/parcial-2/`: `01-app-entrada.png`, `02-app-registro.png`, `03-backend-sgbd.png`, `04-select-registro.png` (el diagrama `architecture.png` ya está).
`propio/docs/img/parcial-3/`: `01-inicio.png` (panel `/`), `02-registro.png`, `03-consulta.png` (`/asuntos` filtrado), `04-reporte.png` (detalle de un expediente), `05-validacion.png` (CURP inválida rechazada), `miniatura-video.png`.
`principal/docs/img/parcial-1/`: `01-articulo-original.png`, `02-repositorio-revision.png`, `03-carpeta-descargada.png`, `04-fuente-datos-esquema.png`.
`principal/docs/img/parcial-2/`: `01-articulo-actualizado.png`, `clon-LeonardRys3005.png`, `consulta-01.png`, `consulta-02.png`, `consulta-03.png`, `modelo-o-normalizacion.png`.
`principal/docs/img/parcial-3/`: `mejora-01.png`, `mejora-02.png`, `mejora-03.png`, `miniatura-video.png`.
Sin contraseñas, tokens ni cadenas de conexión a la vista.

## 3. Llenar los marcadores
Ya están llenos tus datos básicos. Quedan `TEAM_PR_URL` y los `FILL_IN...` (video, issues, commits, artículo). La carpeta ya es `proyectos/3CV2/Despacho-IT`.
Comprueba: `python verificar-portafolio.py proyectos/<grupo>/<equipo>` (no debe dar ERROR; los avisos son lo que falta).

## 4. Rama y Pull Request
Fork de `gabrielhuav/DB-Coursework-2027-1` → rama `entrega-<grupo>-<equipo>` → copia la carpeta (o usa `armar-rama-entrega.ps1`) → **un solo PR** hacia `main`, título y descripción de `PULL_REQUEST.md` (inglés). Revisa *Files changed*.
Pega la URL del PR en `TEAM_PR_URL` del README del equipo y en Classroom (cada integrante).

## 5. Después
Tras el merge: verifica **Merged** y que abren las fichas, los enlaces de los tres parciales y el video (con marcas de tiempo `?t=segundos`).

## Nota sobre IA
La plantilla pide «Disclose any use of generative AI tools in the README». Tú me indicaste omitirla porque el profesor dijo que era un error; si esa indicación aplica a esta plantilla nueva, déjala fuera. Si tienes duda, confírmalo con él: es tu decisión.

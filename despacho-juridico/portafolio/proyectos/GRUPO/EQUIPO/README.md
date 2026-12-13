# Portafolio · Bases de Datos 2027-1 · Grupo GRUPO · Equipo EQUIPO

> Reemplaza `GRUPO`, `EQUIPO`, `USUARIO`, `REPO` y los `[COMPLETAR]`. Convención de enlaces: `{R}` = `https://github.com/USUARIO/REPO/blob/v1.0-final` (etiqueta que contiene el código y los scripts SQL exactos de esta entrega).

## Equipo y aportaciones

| Integrante | Boleta | Aportaciones |
|---|---|---|
| [COMPLETAR nombre] | [COMPLETAR] | Todo el trabajo del equipo (equipo de una persona): diseño ER/EER, modelo relacional y DDL, datos sintéticos, aplicación web, pruebas, despliegue, lectura y mejoras del almacén asignado. |

## Proyectos

| | Proyecto propio | Proyecto asignado |
|---|---|---|
| Tema | Gestión de asuntos de un despacho jurídico civil/familiar de la CDMX (PostgreSQL 16) | Almacén de datos de consumo de agua de la CDMX (esquema en estrella) |
| Ficha | [ficha-proyecto-propio.md](ficha-proyecto-propio.md) | [ficha-proyecto-asignado.md](ficha-proyecto-asignado.md) |
| Código | `{R}/` (este repositorio) | Fork de `gabrielhuav/Data_Warehouse_IJCOPI`: [COMPLETAR URL del fork y etiqueta] |
| Landing / sitio | [COMPLETAR URL de GitHub Pages] | [COMPLETAR URL de GitHub Pages del fork] |

## Video de demostración
[COMPLETAR — pendiente]: enlace de YouTube (visible para cualquiera con el enlace) y marcas de tiempo.
- Proyecto propio: 00:00 [COMPLETAR]
- Proyecto asignado: [COMPLETAR mm:ss]

## Evidencias por parcial

### Primer parcial
| # | Elemento | Proyecto propio | Proyecto asignado |
|---|---|---|---|
| 1 | Idea, problema, alcance | [ficha §1](ficha-proyecto-propio.md#1-idea-problema-y-alcance) | [ficha §1](ficha-proyecto-asignado.md#1-repositorio-y-lectura-del-artículo) |
| 2 | ER y EER | `img/er-despacho-chen.svg` (editable: `.drawio`) y [ficha §2](ficha-proyecto-propio.md#2-modelos-er-y-eer) | — |
| 3 | Conversión al relacional y DDL | [ficha §3](ficha-proyecto-propio.md#3-conversión-del-eer-al-modelo-relacional), `{R}/db/migrations/001-esquema.sql` | — |
| 4 | Landing page | [COMPLETAR URL pública] | [COMPLETAR] |
| 5 | Presentaciones / fichas de lectura | [COMPLETAR enlace a la presentación del primer parcial] | [COMPLETAR enlace a las fichas de lectura] |
| 6 | Capturas | `evidencias-capturas/parcial1/` (4 propias + 4 asignadas, con pie) | |

### Segundo parcial
| # | Elemento | Proyecto propio | Proyecto asignado |
|---|---|---|---|
| 1 | Aplicación pública + registro verificado con SELECT | [ficha §4](ficha-proyecto-propio.md#4-aplicación-pública-y-arquitectura), URL: [COMPLETAR URL ngrok del momento de la prueba] | — |
| 2 | Diagrama de arquitectura | `img/arquitectura.png` / `img/arquitectura.mmd` | — |
| 3 | Normalización (P6-8) y consulta en RelaX | `{R}/normalizacion/normalizacion.md`, `{R}/algebra/algebra.md`, `{R}/relax/consultas-relax.txt` | `{R}/normalizacion/almacen-y-formas-normales.md`, `{R}/asignado/consultas-asignado.md`, `{R}/asignado/relax/` |
| 4 | Manuscrito actualizado | — | Agua · manuscrito v3 con grafo: [ficha §2](ficha-proyecto-asignado.md#2-manuscrito-actualizado-v3-con-grafo) |
| 5 | Propuestas de mejora | — | [ficha §3](ficha-proyecto-asignado.md#3-mejoras-propuestas-y-su-prueba) |
| 6 | Capturas | `evidencias-capturas/parcial2/` | incluye la captura del clon de cada integrante |

### Tercer parcial
| # | Elemento | Proyecto propio | Proyecto asignado |
|---|---|---|---|
| 1 | Versión final y cómo reproducirla | [ficha §5](ficha-proyecto-propio.md#5-versión-final-y-cómo-reproducirla) | — |
| 2 | Mejoras implementadas y verificadas | — | [ficha §4](ficha-proyecto-asignado.md#4-mejoras-implementadas-y-verificadas) y `{R}/asignado/mejoras/` |
| 3 | Modelos finales | [ficha §6](ficha-proyecto-propio.md#6-modelos-finales) | sin cambios al esquema (las mejoras agregan restricciones, una vista y un rol) |
| 4 | Prácticas del bloque integrado (hasta la 11) | [ficha §7](ficha-proyecto-propio.md#7-prácticas-aplicables-y-actividades-adicionales) | |
| 5 | Capturas finales | `evidencias-capturas/parcial3/` (5 propias + 1 por mejora) | |

## Cómo probar (resumen)
```bash
git clone https://github.com/USUARIO/REPO && cd REPO && git checkout v1.0-final
cp .env.example .env
docker compose run --build --rm pruebas      # recrea la base, carga datos, corre 23 pasos; debe terminar con "TODO BIEN"
docker compose up --build                    # app en http://localhost:8000
```
Las credenciales reales **no** están en el repositorio (`.env` está ignorado por git).

#!/usr/bin/env bash
# UN SOLO COMANDO que recrea la base, la puebla, corre todas las pruebas y regenera la evidencia.
# Falla (código distinto de 0) si cualquier paso falla. No pide nada al usuario.
# Variables (con valores de prueba por omisión, ver .env.example):
#   PGHOST PGPORT DB_NAME ADMIN_DB_USER ADMIN_DB_PASSWORD APP_DB_PASSWORD CONSULTA_DB_PASSWORD
set -uo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && { set -a; . ./.env; set +a; }
export PGHOST="${PGHOST:-localhost}" PGPORT="${PGPORT:-5432}"
export DB_NAME="${DB_NAME:-despacho}"
export ADMIN_DB_USER="${ADMIN_DB_USER:-despacho_admin}" ADMIN_DB_PASSWORD="${ADMIN_DB_PASSWORD:-admin_prueba_cambiar}"
export APP_DB_USER="${APP_DB_USER:-despacho_app}" APP_DB_PASSWORD="${APP_DB_PASSWORD:-app_prueba_cambiar}"
export CONSULTA_DB_PASSWORD="${CONSULTA_DB_PASSWORD:-consulta_prueba_cambiar}"
export PGUSER="$ADMIN_DB_USER" PGPASSWORD="$ADMIN_DB_PASSWORD" PGDATABASE="$DB_NAME"
mkdir -p evidencias permisos
fallos=0; pasos=0
paso() {  # nombre comando...
    local nombre="$1"; shift; pasos=$((pasos + 1))
    if "$@" > "evidencias/$nombre.txt" 2>&1; then echo "  OK     $nombre"
    else echo "  FALLA  $nombre  (ver evidencias/$nombre.txt)"; tail -5 "evidencias/$nombre.txt" | sed 's/^/         /'; fallos=$((fallos + 1)); fi
}
psqlf() { psql -X -q -v ON_ERROR_STOP=1 "$@"; }

echo "== Esperando al gestor en $PGHOST:$PGPORT"
for i in $(seq 1 60); do pg_isready -q -h "$PGHOST" -p "$PGPORT" && break; sleep 1; done
pg_isready -q -h "$PGHOST" -p "$PGPORT" || { echo "El gestor no responde"; exit 1; }

echo "== Datos: el generador es determinista (mismos CSV siempre)"
antes=$(cat db/seed/datos/*.csv | md5sum); python3 db/seed/generar_datos.py > evidencias/generar-datos.txt
[ "$antes" = "$(cat db/seed/datos/*.csv | md5sum)" ] && echo "  OK     generar-datos" || { echo "  FALLA  los CSV cambiaron al regenerarse"; fallos=$((fallos + 1)); }

echo "== Base: borrar, migrar y poblar (dos veces seguidas) y repetir la carga"
paso recrear-1 ./db/recrear-base.sh
paso recrear-2 ./db/recrear-base.sh
paso poblar-repetido env PGUSER="$APP_DB_USER" PGPASSWORD="$APP_DB_PASSWORD" ./db/poblar/poblar.sh

echo "== Pruebas sobre la base (todas dejan los datos intactos)"
paso 01-dominios       psqlf -f tests/01-dominios.sql
paso 02-referencial    psqlf -f tests/02-referencial.sql
paso 03-disparadores   psqlf -f tests/03-disparadores.sql
paso 04-procedimientos psqlf -f tests/04-procedimientos.sql
paso 05-permisos       ./tests/05-permisos.sh
paso 06-vistas         psqlf -f tests/06-vistas.sql

echo "== Consultas: 30 consultas SQL, verificación independiente en Python, informe"
paso consultas-verificacion python3 tests/verificar_consultas.py
paso consultas-md          python3 tests/generar_consultas_md.py
for f in consultas/individual/*.sql; do [ -e "$f" ] && paso "individual-$(basename "$f" .sql)" psqlf -f "$f"; done

echo "== Álgebra y cálculo: muestra de RelaX, comprobación en SQL, normalización"
paso relax-grupo       python3 relax/exportar_grupo.py --esquema
paso algebra-calculo   python3 tests/generar_algebra_calculo.py
paso docs-esquema      python3 tests/generar_docs_esquema.py
paso normalizacion     psqlf -f normalizacion/demo-descomposicion.sql
paso portabilidad-sqlite python3 portabilidad/portar_sqlite.py

echo "== Pruebas que modifican datos: sobre una COPIA (despacho_pruebas)"
psql -X -q -d postgres -c "DROP DATABASE IF EXISTS despacho_pruebas WITH (FORCE)" -c "CREATE DATABASE despacho_pruebas TEMPLATE \"$DB_NAME\""
paso 07-transacciones  psqlf -d despacho_pruebas -f tests/07-transacciones.sql
paso 08-rendimiento    psqlf -d despacho_pruebas -f tests/08-rendimiento.sql
paso 08b-copy-vs-insert env PGDATABASE=despacho_pruebas python3 tests/comparar_carga.py
paso 09-app            env DB_NAME=despacho_pruebas PGDATABASE=despacho_pruebas PGUSER="$APP_DB_USER" PGPASSWORD="$APP_DB_PASSWORD" python3 tests/09-app.py
psql -X -q -d postgres -c "DROP DATABASE IF EXISTS despacho_pruebas WITH (FORCE)"

echo
if [ $fallos -eq 0 ]; then echo "TODO BIEN: $pasos pasos sin errores."; else echo "HAY $fallos FALLO(S) de $pasos pasos."; fi
exit $((fallos > 0))

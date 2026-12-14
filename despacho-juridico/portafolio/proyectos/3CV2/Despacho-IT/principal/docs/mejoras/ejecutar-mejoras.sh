#!/usr/bin/env bash
# Aplica las 3 mejoras sobre una COPIA del almacén (no toca la base original).
# Uso:  ./ejecutar-mejoras.sh [base_origen=data_warehouse]   (requiere acceso de superusuario a psql)
set -euo pipefail
ORIGEN="${1:-data_warehouse}"; COPIA="${ORIGEN}_mejoras"; DIR="$(cd "$(dirname "$0")" && pwd)"
PSQL="${PSQL:-sudo -u postgres psql -X -q}"
$PSQL -d postgres -c "DROP DATABASE IF EXISTS $COPIA" -c "CREATE DATABASE $COPIA TEMPLATE $ORIGEN"
for f in m1-restricciones-dominio m2-vista-grano-colonia m3-rol-solo-lectura; do
  echo; echo "########## $f"
  $PSQL -d "$COPIA" -v dbname="$COPIA" -v lectura_pass="${LECTURA_PASS:-lectura_prueba_cambiar}" -f "$DIR/$f.sql" 2>&1
done
$PSQL -d postgres -c "DROP DATABASE $COPIA" -c "DROP ROLE IF EXISTS dw_lectura"

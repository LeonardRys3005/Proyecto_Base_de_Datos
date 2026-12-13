#!/usr/bin/env bash
# Carga los CSV de db/seed/datos con el rol de la aplicación (no con el admin).
# Variables: PGHOST PGPORT PGDATABASE APP_DB_USER APP_DB_PASSWORD
set -euo pipefail
cd "$(dirname "$0")/../seed/datos"
export PGHOST="${PGHOST:-localhost}" PGPORT="${PGPORT:-5432}" PGDATABASE="${PGDATABASE:-despacho}"
export PGUSER="${APP_DB_USER:-despacho_app}"
export PGPASSWORD="${APP_DB_PASSWORD:?Define APP_DB_PASSWORD (ver .env.example)}"
inicio=$(date +%s.%N)
psql -X -v ON_ERROR_STOP=1 --single-transaction -f ../../poblar/poblar.sql
fin=$(date +%s.%N)
printf -- '--- poblar.sh terminó en %.2f s\n' "$(echo "$fin - $inicio" | bc)"

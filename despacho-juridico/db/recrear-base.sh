#!/usr/bin/env bash
# Práctica 9-12, ejercicio 2.1: borra y recrea TODA la base desde cero.
# Es repetible: se puede ejecutar dos veces seguidas sin errores.
# Variables: PGHOST PGPORT DB_NAME ADMIN_DB_USER ADMIN_DB_PASSWORD
#            APP_DB_PASSWORD CONSULTA_DB_PASSWORD
set -euo pipefail
raiz="$(cd "$(dirname "$0")/.." && pwd)"
export PGHOST="${PGHOST:-localhost}" PGPORT="${PGPORT:-5432}"
export PGUSER="${ADMIN_DB_USER:-despacho_admin}"
export PGPASSWORD="${ADMIN_DB_PASSWORD:?Define ADMIN_DB_PASSWORD (ver .env.example)}"
DB="${DB_NAME:-despacho}"
vars=(-v "admin_pass=$ADMIN_DB_PASSWORD" -v "app_pass=${APP_DB_PASSWORD:?}" -v "consulta_pass=${CONSULTA_DB_PASSWORD:?}")

echo "== Borrando y creando la base $DB"
psql -X -v ON_ERROR_STOP=1 -d postgres -c "DROP DATABASE IF EXISTS \"$DB\" WITH (FORCE)"
psql -X -v ON_ERROR_STOP=1 -d postgres -c "CREATE DATABASE \"$DB\" ENCODING 'UTF8'"

for f in "$raiz"/db/migrations/*.sql; do
    echo "== Migración $(basename "$f")"
    psql -X -q -v ON_ERROR_STOP=1 --single-transaction "${vars[@]}" -d "$DB" -f "$f"
done

echo "== Poblando"
PGDATABASE="$DB" APP_DB_PASSWORD="$APP_DB_PASSWORD" "$raiz/db/poblar/poblar.sh"
echo "== Base $DB lista"

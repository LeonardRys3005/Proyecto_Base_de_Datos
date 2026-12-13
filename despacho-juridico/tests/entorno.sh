# Carga .env y apunta a la base local de pruebas. Uso: . tests/entorno.sh
cd "$(dirname "${BASH_SOURCE[0]}")/.." || return
set -a; . ./.env; set +a
export PGHOST="${PGHOST:-localhost}" PGPORT="${PGPORT_LOCAL:-5432}" PGUSER="$ADMIN_DB_USER" PGPASSWORD="$ADMIN_DB_PASSWORD" PGDATABASE="$DB_NAME"

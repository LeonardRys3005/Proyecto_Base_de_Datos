#!/usr/bin/env bash
# Práctica 4 ejercicio 1.6 y Práctica 9-12 ejercicio 4.4: cada rol con una operación
# permitida y una negada, REVOKE y matriz de permisos. Sale con código 1 si algo difiere.
set -uo pipefail
cd "$(dirname "$0")/.."
export PGHOST="${PGHOST:-localhost}" PGPORT="${PGPORT:-5432}"
DB="${DB_NAME:-despacho}"
fallos=0
intenta() {  # rol clave sql esperado(ok|error) descripcion [patron]
    local salida rc
    salida=$(PGPASSWORD="$2" psql -X -q -At -U "$1" -d "$DB" -c "$3" 2>&1); rc=$?
    if [ "$4" = ok ] && [ $rc -eq 0 ]; then
        echo "OK     [$1] PERMITIDO: $5"
    elif [ "$4" = error ] && [ $rc -ne 0 ] && { [ -z "${6:-}" ] || grep -q "$6" <<<"$salida"; }; then
        echo "OK     [$1] NEGADO:    $5"; echo "         gestor: $(head -1 <<<"$salida")"
    else
        echo "FALLA  [$1] $5 (rc=$rc) $salida"; fallos=$((fallos+1))
    fi
}
APP=despacho_app;  AP="${APP_DB_PASSWORD:?}"
CON=despacho_consulta; CP="${CONSULTA_DB_PASSWORD:?}"
ADM="${ADMIN_DB_USER:-despacho_admin}"; AD="${ADMIN_DB_PASSWORD:?}"

echo "== despacho_app (la aplicación web y la carga)"
intenta $APP $AP "SELECT count(*) FROM asunto" ok "leer asuntos"
intenta $APP $AP "UPDATE juzgado SET domicilio = domicilio WHERE id_juzgado = 1" ok "actualizar un juzgado (necesario para la carga)"
intenta $APP $AP "DELETE FROM asunto WHERE false" error "borrar asuntos (la aplicación no borra)" "permission denied"
intenta $APP $AP "DROP TABLE juzgado" error "borrar una tabla" "must be owner"
intenta $APP $AP "CALL registrar_actuacion(999999, 'promocion', DATE '2026-12-10', NULL, NULL)" error "ejecutar un procedimiento (llega hasta su validación, no hay error de permiso)" "no existe"
echo "== despacho_consulta (reportes, solo lectura)"
intenta $CON $CP "SELECT count(*) FROM v_asunto_resumen" ok "leer la vista resumen de asuntos"
intenta $CON $CP "SELECT count(*) FROM juzgado" ok "leer el catálogo de juzgados"
intenta $CON $CP "SELECT count(*) FROM parte" error "leer datos personales de las partes" "permission denied"
intenta $CON $CP "UPDATE juzgado SET domicilio = domicilio" error "modificar un juzgado" "permission denied"
intenta $CON $CP "CALL cerrar_asunto(1, 'concluido')" error "ejecutar un procedimiento" "permission denied"
echo "== despacho_admin (migraciones y mantenimiento)"
intenta $ADM $AD "SELECT count(*) FROM parte" ok "leer cualquier tabla"
intenta $ADM $AD "UPDATE juzgado SET domicilio = domicilio WHERE id_juzgado = 1" ok "modificar datos"

echo "== REVOKE: se retira UPDATE sobre juzgado al rol de la aplicación"
PGPASSWORD="$AD" psql -X -q -U "$ADM" -d "$DB" -c "REVOKE UPDATE ON juzgado FROM $APP"
intenta $APP $AP "UPDATE juzgado SET domicilio = domicilio WHERE id_juzgado = 1" error "la misma operación de antes, ahora sin permiso" "permission denied"
PGPASSWORD="$AD" psql -X -q -U "$ADM" -d "$DB" -c "GRANT UPDATE ON juzgado TO $APP"
intenta $APP $AP "UPDATE juzgado SET domicilio = domicilio WHERE id_juzgado = 1" ok "con GRANT de nuevo vuelve a funcionar"

echo "== Matriz de permisos (S=SELECT I=INSERT U=UPDATE D=DELETE; - = ninguno)"
PGPASSWORD="$AD" psql -X -q -At -F ' | ' -U "$ADM" -d "$DB" -f tests/matriz-permisos.sql > permisos/matriz.md
cat permisos/matriz.md
[ $fallos -eq 0 ] && echo "== Permisos: todo como se esperaba" || { echo "== Permisos: $fallos fallos"; exit 1; }

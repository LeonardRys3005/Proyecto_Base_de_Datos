-- Matriz rol x objeto en Markdown (tablas y vistas del esquema public).
SELECT '| Objeto | despacho_admin | despacho_app | despacho_consulta |';
SELECT '|---|---|---|---|';
SELECT format('| %s | %s | %s | %s |', c.relname,
    p.adm, p.app, p.con)
  FROM pg_class c
  JOIN pg_namespace n ON n.oid = c.relnamespace AND n.nspname = 'public'
  CROSS JOIN LATERAL (
    SELECT
      coalesce(nullif(concat_ws('',
        CASE WHEN has_table_privilege('despacho_admin',    c.oid, 'SELECT') THEN 'S' END,
        CASE WHEN has_table_privilege('despacho_admin',    c.oid, 'INSERT') THEN 'I' END,
        CASE WHEN has_table_privilege('despacho_admin',    c.oid, 'UPDATE') THEN 'U' END,
        CASE WHEN has_table_privilege('despacho_admin',    c.oid, 'DELETE') THEN 'D' END), ''), '-') AS adm,
      coalesce(nullif(concat_ws('',
        CASE WHEN has_table_privilege('despacho_app',      c.oid, 'SELECT') THEN 'S' END,
        CASE WHEN has_table_privilege('despacho_app',      c.oid, 'INSERT') THEN 'I' END,
        CASE WHEN has_table_privilege('despacho_app',      c.oid, 'UPDATE') THEN 'U' END,
        CASE WHEN has_table_privilege('despacho_app',      c.oid, 'DELETE') THEN 'D' END), ''), '-') AS app,
      coalesce(nullif(concat_ws('',
        CASE WHEN has_table_privilege('despacho_consulta', c.oid, 'SELECT') THEN 'S' END,
        CASE WHEN has_table_privilege('despacho_consulta', c.oid, 'INSERT') THEN 'I' END,
        CASE WHEN has_table_privilege('despacho_consulta', c.oid, 'UPDATE') THEN 'U' END,
        CASE WHEN has_table_privilege('despacho_consulta', c.oid, 'DELETE') THEN 'D' END), ''), '-') AS con
  ) p
 WHERE c.relkind IN ('r', 'v')
 ORDER BY c.relkind DESC, c.relname;

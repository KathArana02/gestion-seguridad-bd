-- LAB-03 | Actividad 4: información técnica para el catálogo
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

-- Actualiza las estadísticas para que filas_estimadas no muestre -1
ANALYZE;

SELECT n.nspname AS esquema,
       c.relname AS tabla,
       pg_get_userbyid(c.relowner) AS propietario_tecnico,
       c.reltuples::bigint AS filas_estimadas,
       pg_size_pretty(pg_total_relation_size(c.oid)) AS tamano,
       left(obj_description(c.oid, 'pg_class'), 40) AS descripcion
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'r'
  AND n.nspname NOT IN ('pg_catalog', 'information_schema')
ORDER BY 1, 2;

-- relkind = 'r' solo lista tablas. La vista dba.bitacora no aparece,
-- pero también es un activo y se incluyó en el catálogo.

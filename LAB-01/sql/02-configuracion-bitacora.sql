-- LAB-01 | Actividades 4 y 7: configuración de la bitácora
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

-- Ajuste propio, no incluido en la guía: evita que el archivo rote a medianoche UTC
-- (17:00 hora local) y que la vista dba.bitacora deje de mostrar los eventos anteriores.
ALTER SYSTEM SET log_rotation_age = 0;

-- Actividad 4
ALTER SYSTEM SET log_connections = on;
ALTER SYSTEM SET log_disconnections = on;
ALTER SYSTEM SET log_line_prefix = '%m [%p] user=%u db=%d app=%a client=%h ';
ALTER SYSTEM SET log_statement = 'ddl';
SELECT pg_reload_conf();

-- Verificar en una sesión NUEVA: log_connections y log_disconnections
-- conservan su valor anterior en las sesiones que ya estaban abiertas.
SELECT name, setting, source, sourcefile FROM pg_settings
WHERE name IN ('log_connections', 'log_disconnections', 'log_line_prefix',
               'log_statement', 'log_rotation_age');

-- Actividad 7: registrar también las modificaciones de datos
ALTER SYSTEM SET log_statement = 'mod';
SELECT pg_reload_conf();

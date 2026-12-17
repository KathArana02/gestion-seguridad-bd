-- LAB-01 | Actividad 2: colector de bitácora y vista de consulta
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

-- 1. Activar el colector. Requiere reiniciar el servidor.
ALTER SYSTEM SET logging_collector = on;

-- 2. Reinicio, desde PowerShell (no es SQL):
--    docker restart dba-u3-pg

-- 3. Comprobar el resultado en una sesión nueva
SELECT name, setting, source FROM pg_settings WHERE name = 'logging_collector';
SELECT pg_current_logfile();

-- 4. Vista para leer la bitácora con SQL, de uso exclusivo del administrador
CREATE SCHEMA dba;
REVOKE ALL ON SCHEMA dba FROM PUBLIC;

CREATE VIEW dba.bitacora AS
SELECT t.n AS num, t.linea
FROM regexp_split_to_table(pg_read_file(pg_current_logfile()), E'\n')
WITH ORDINALITY AS t(linea, n)
WHERE t.linea <> '';

-- 5. Últimas 10 líneas
SELECT num, linea FROM dba.bitacora ORDER BY num DESC LIMIT 10;

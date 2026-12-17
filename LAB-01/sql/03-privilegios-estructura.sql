-- LAB-01 | Actividad 6: cambios de privilegios y de estructura
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

REVOKE UPDATE ON clientes FROM soporte_ana;
GRANT UPDATE ON clientes TO app_ventas;
ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);

-- Demostración de que la bitácora puede filtrar secretos.
-- La contraseña de práctica se sustituyó por <REDACTED> para la entrega.
CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';
DROP ROLE rol_temporal;

-- Sentencias registradas
SELECT linea FROM dba.bitacora WHERE linea LIKE '%statement:%' ORDER BY num;

-- LAB-03 | Actividad 7: registro de cambios y conciliación
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

-- 1. Registro de solicitudes de cambio
CREATE SCHEMA gobierno;
REVOKE ALL ON SCHEMA gobierno FROM PUBLIC;
CREATE TABLE gobierno.solicitudes_cambio (
  folio TEXT PRIMARY KEY,
  descripcion TEXT NOT NULL,
  solicitado_por TEXT NOT NULL,
  aprobado_por TEXT,
  ambiente TEXT NOT NULL CHECK (ambiente IN ('desarrollo', 'pruebas', 'produccion')),
  fecha_aprobacion TIMESTAMPTZ,
  ventana_inicio TIMESTAMPTZ,
  ventana_fin TIMESTAMPTZ
);
COMMENT ON TABLE gobierno.solicitudes_cambio IS 'Registro de solicitudes de cambio en la base comercial. Propietario: Comité de cambios. Custodio: DBA. Evidencia de POL-06.';

-- 2. Solicitud aprobada. La fecha de aprobación está simulada para la práctica.
INSERT INTO gobierno.solicitudes_cambio VALUES
('CAM-2026-014', 'Agregar columna canal_alta a clientes', 'Gerencia Comercial',
 'Comité de cambios', 'produccion', now() - interval '1 day',
 now() - interval '5 minutes', now() + interval '1 hour');

-- 3. Cambio autorizado, dentro de su ventana
ALTER TABLE clientes ADD COLUMN canal_alta VARCHAR(20);
COMMENT ON COLUMN clientes.canal_alta IS 'Canal por el que se registró el cliente. Cambio CAM-2026-014.';

SELECT folio, aprobado_por,
       ventana_inicio <= now() AND now() <= ventana_fin AS dentro_de_ventana
FROM gobierno.solicitudes_cambio;

-- 4. Cambios de estructura y privilegios en la bitácora.
--    La línea 33 contiene una contraseña: se oculta cualquier valor que siga a PASSWORD.
--    En la ejecución original se ocultó con replace() y el texto exacto de la contraseña;
--    aquí se usa un patrón para no escribirla en este archivo.
SELECT num,
       substr(linea, 1, 19) AS momento,
       substring(linea from 'user=([^ ]*)') AS usuario,
       left(regexp_replace(substring(linea from 'statement: (.*)$'),
            'PASSWORD ''[^'']*''', 'PASSWORD ''<REDACTED>'''), 90) AS sentencia
FROM dba.bitacora
WHERE linea ~ 'statement: (CREATE|ALTER|DROP|GRANT|REVOKE)'
ORDER BY num;

-- LAB-03 | Actividad 3: diccionario de datos dentro del motor
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

COMMENT ON TABLE clientes IS 'Clientes de Comercializadora Norte. Propietario: Gerencia Comercial. Custodio: DBA. Clasificación: confidencial (contiene datos personales).';
COMMENT ON COLUMN clientes.id IS 'Identificador interno del cliente. Generado por el sistema.';
COMMENT ON COLUMN clientes.nombre IS 'Nombre completo. Dato personal identificador directo.';
COMMENT ON COLUMN clientes.correo IS 'Correo de contacto. Dato personal. Uso: notificaciones al cliente.';
COMMENT ON COLUMN clientes.telefono IS 'Teléfono de contacto a 10 dígitos. Dato personal. Uso: atención al cliente.';
COMMENT ON COLUMN clientes.rfc IS 'RFC del cliente. Dato personal. Uso: facturación. Cambios auditados en auditoria.cambios_clientes.';
COMMENT ON COLUMN clientes.edad IS 'Edad en años cumplidos. Dato personal. Uso: analítica agregada.';
COMMENT ON COLUMN clientes.ciudad IS 'Ciudad de residencia. Dato personal indirecto. Uso: logística y analítica agregada.';
COMMENT ON COLUMN clientes.codigo_postal IS 'Código postal a 5 dígitos. Dato personal indirecto. Uso: entregas.';
COMMENT ON COLUMN clientes.fecha_alta IS 'Fecha de registro del cliente. Generada por el sistema.';
COMMENT ON COLUMN clientes.segmento IS 'Segmento comercial asignado al cliente. Dato interno. Uso: campañas comerciales.';
-- canal_alta se agregó y comentó en la Actividad 7 (04-registro-cambios.sql).

-- Consulta del diccionario
SELECT c.ordinal_position AS pos,
       c.column_name AS columna,
       c.data_type AS tipo,
       c.character_maximum_length AS longitud,
       c.is_nullable AS nulos,
       col_description('public.clientes'::regclass, c.ordinal_position) AS descripcion
FROM information_schema.columns c
WHERE c.table_schema = 'public' AND c.table_name = 'clientes'
ORDER BY c.ordinal_position;

-- El archivo diccionario-clientes.csv se exportó con psql --csv dentro del
-- contenedor, después de la Actividad 7, para incluir la columna canal_alta.

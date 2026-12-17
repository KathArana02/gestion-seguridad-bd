-- LAB-03 | Actividad 1: calidad de datos desde la operación
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

-- 1. Dos registros con errores a propósito. Ejecutar UNA sola vez y no eliminarlos:
--    forman parte de los hallazgos del expediente. Los datos son ficticios.
INSERT INTO clientes (nombre, correo, telefono, rfc, edad, ciudad, codigo_postal) VALUES
('Ana Lopez', 'ANA.LOPEZ@example.test', '6671234567', 'LOAA850315AB', 41, 'Culiacan', '80000'),
('Jorge Díaz', 'sin-correo', '667', NULL, -3, 'Culiacán', '8000');

-- 2. Posibles duplicados por correo, sin distinguir mayúsculas
SELECT lower(correo) AS correo_normalizado, count(*) AS registros,
       string_agg(id::text, ', ') AS ids
FROM clientes
GROUP BY lower(correo)
HAVING count(*) > 1;

-- 3. RFC ausente o con formato no válido
--    Solo revisa el formato; no comprueba que el RFC exista ante el SAT.
SELECT id, nombre, rfc
FROM clientes
WHERE rfc IS NULL OR rfc !~ '^[A-ZÑ&]{3,4}[0-9]{6}[A-Z0-9]{3}$';

-- 4. Correo con formato no válido
SELECT id, nombre, correo
FROM clientes
WHERE correo !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$';

-- 5. Edad fuera de rango
SELECT id, nombre, edad
FROM clientes
WHERE edad IS NOT NULL AND (edad < 18 OR edad > 120);

-- 6. Completitud
SELECT count(*) AS total,
       count(*) FILTER (WHERE telefono IS NULL) AS sin_telefono,
       count(*) FILTER (WHERE rfc IS NULL) AS sin_rfc
FROM clientes;

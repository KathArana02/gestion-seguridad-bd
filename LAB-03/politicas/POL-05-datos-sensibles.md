# POL-05 — Uso de datos sensibles

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Estado:** propuesta, pendiente de aprobación.

## Objetivo

Reducir el riesgo de que los datos personales se consulten, copien o modifiquen sin una finalidad autorizada, y asegurar que un incidente pueda investigarse.

## Alcance

Columnas con datos personales de `clientes` en PostgreSQL y MongoDB: nombre, correo, teléfono, RFC, edad, ciudad y código postal. Incluye sus copias en auditoría, bitácoras, perfilador, respaldos y exportaciones, en todos los ambientes.

## Regla

1. Solo acceden a datos personales las cuentas con una finalidad registrada en `evidencias/03-diccionario.md` y aprobada por el propietario. Soporte consulta el RFC enmascarado.
2. Toda modificación de `clientes` en PostgreSQL debe quedar en `auditoria.cambios_clientes`. El disparador solo puede desactivarse con una solicitud aprobada por Auditoría interna.
3. En desarrollo y pruebas no se usan datos personales reales, y ninguna exportación o bitácora se comparte sin revisar que no contenga contraseñas ni datos personales innecesarios.

## Responsable

- **Decide** quién accede y para qué: Gerencia Comercial.
- **Ejecuta** los controles: el DBA.
- **Investiga** los usos indebidos: Auditoría interna, que puede suspender la eliminación de registros según POL-03.

## Excepciones

- Auditoría interna puede consultar datos completos durante una investigación con folio.
- La prueba trimestral de POL-02 usa datos reales solo en un ambiente aislado, con los controles de producción, y la copia se elimina al terminar. La autoriza Gerencia Comercial.

## Evidencia

- Modificaciones: `auditoria.cambios_clientes` (`evidencias/E4-muestra-auditoria.txt`) y `evidencias/E5-bitacora-postgresql.log` (ejemplo: L110).
- Disparador habilitado: `evidencias/E3-disparadores.txt`.
- **Hoy no existe** registro de las lecturas en PostgreSQL: la bitácora muestra que `soporte_ana` se conectó (L136 a L139), pero no qué consultó.
- **Hoy no existe** la vista enmascarada en este servidor: `soporte_ana` puede leer toda la tabla (`evidencias/E2-privilegios.txt`).

## Revisión

Cada 12 meses, o después de un incidente con datos personales.

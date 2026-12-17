# POL-03 — Retención

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Estado:** propuesta, pendiente de aprobación.

## Objetivo

Conservar los datos y la evidencia el tiempo necesario, y no más, para reducir a la vez la pérdida de pruebas y la exposición de datos personales.

## Alcance

Datos de clientes, auditoría, registro de cambios y bitácoras de PostgreSQL y MongoDB en producción, con sus copias y exportaciones.

## Regla

1. Las bitácoras de accesos y modificaciones, la auditoría de clientes y las exportaciones del perfilador se conservan 12 meses. Los registros de privilegios, las instantáneas y las solicitudes de cambio, 24 meses. El detalle está en `evidencias/05-conservacion.md`.
2. Los datos de clientes se conservan mientras exista la relación comercial. Después: **plazo a confirmar con el área jurídica**. Mientras no se confirme, no se eliminan.
3. Al vencer el plazo, el DBA elimina los registros y sus copias en un máximo de 30 días, con autorización escrita, y levanta un acta.

## Responsable

- **Decide** sobre datos de clientes: Gerencia Comercial, con el área jurídica.
- **Decide** sobre bitácoras y auditoría: Auditoría interna, con el área jurídica.
- **Ejecuta:** el DBA.

## Excepciones

- Si hay una investigación abierta (POL-05) o un requerimiento legal, se suspende la eliminación de los registros relacionados hasta el cierre. Lo ordena Auditoría interna.
- Si procede eliminar los datos personales de un cliente antes del plazo, en la auditoría se sustituyen sus valores y se conservan los metadatos. Lo autorizan Auditoría interna y el área jurídica.

## Evidencia

- Bitácoras exportadas con hash: `evidencias/E5-bitacora-postgresql.log` y `.sha256`, y `evidencias/E6-mongodb/hashes.sha256`.
- **Hoy no existen** actas de eliminación, exportaciones automáticas ni un calendario de vencimientos.

## Revisión

Cada 12 meses, o cuando el área jurídica informe un cambio en las obligaciones.

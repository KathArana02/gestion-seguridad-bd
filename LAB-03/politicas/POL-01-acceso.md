# POL-01 — Acceso

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Estado:** propuesta, pendiente de aprobación.

## Objetivo

Evitar que una persona o aplicación tenga más permisos de los que necesita o los conserve cuando ya no le corresponden.

## Alcance

Todas las cuentas y roles de PostgreSQL (`dba-u3-pg`) y MongoDB (`dba-u3-mongo`), incluidos los administradores, en los ambientes de desarrollo, pruebas y producción.

## Regla

1. Todo acceso nuevo, ampliado o retirado en producción requiere una solicitud con folio, aprobada por el propietario del dato antes de ejecutarse.
2. Auditoría interna compara cada mes los `GRANT`, `REVOKE` y cambios de roles con las solicitudes aprobadas.
3. Cada propietario revisa cada tres meses la lista de permisos vigentes y pide retirar los que no se justifiquen en un máximo de cinco días hábiles.

## Responsable

- **Solicita:** el jefe del área que necesita el acceso.
- **Decide:** el propietario del dato, según `evidencias/02-responsables.md`.
- **Ejecuta:** el DBA.
- **Verifica:** Auditoría interna.

## Excepciones

En una emergencia que detenga el servicio, el responsable de TI puede autorizar un acceso temporal de hasta 24 horas. La solicitud debe registrarse y aprobarse el siguiente día hábil.

## Evidencia

- `GRANT` y `REVOKE` en `evidencias/E5-bitacora-postgresql.log` (ejemplo: L30 y L31).
- Permisos vigentes en `evidencias/E2-privilegios.txt`.
- En MongoDB, colección `auditoria.instantaneas_privilegios` (LAB-02, Actividad 7). Detecta el cambio, pero no su autor.
- **Hoy no existen** solicitudes de acceso con folio ni actas de revisión. Se propone registrarlas en `gobierno.solicitudes_cambio`.

## Revisión

Cada 12 meses, o después de un incidente de acceso.

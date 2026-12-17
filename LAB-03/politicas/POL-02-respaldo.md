# POL-02 — Respaldo

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Estado:** propuesta, pendiente de aprobación.

## Objetivo

Reducir el riesgo de perder datos, evidencia o reglas por una falla, un error humano o un ataque.

## Alcance

En producción: base `comercial` de PostgreSQL con sus esquemas `public`, `auditoria`, `gobierno` y `dba`, y sus roles; base `comercial` y colecciones de usuarios y de auditoría de MongoDB. Las bitácoras exportadas se rigen por POL-03.

## Regla

1. Cada conjunto del alcance se respalda al menos una vez al día y se conserva 30 días, con una copia fuera del servidor de origen.
2. Todo respaldo se protege igual que los datos originales, porque contiene los mismos datos personales.
3. Cada tres meses se restaura un respaldo en un ambiente aislado para comprobar que sirve. Un respaldo que no se ha probado no se considera válido.

El procedimiento técnico se definirá en la Unidad V.

## Responsable

- **Decide** la frecuencia y cuánta información es aceptable perder: Gerencia Comercial. Con un respaldo diario pueden perderse hasta 24 horas de cambios.
- **Ejecuta:** el DBA.
- **Verifica** que el respaldo sirve: una persona distinta a quien lo generó, con resultado informado a Auditoría interna.

## Excepciones

Los datos ficticios de desarrollo y pruebas pueden quedar sin respaldo si pueden generarse de nuevo. Lo autoriza el responsable de TI.

## Evidencia

**Hoy no existe.** Los laboratorios no generaron respaldos ni pruebas de restauración. La evidencia esperada es una lista diaria de respaldos con fecha, tamaño, resultado y hash, y un acta trimestral de la prueba.

## Revisión

Cada 12 meses, y al terminar el diseño técnico de la Unidad V.

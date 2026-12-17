# POL-04 — Restauración

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Estado:** propuesta, pendiente de aprobación.

## Objetivo

Evitar que una restauración no autorizada o mal hecha elimine datos recientes, destruya evidencia o reactive datos que ya debían estar eliminados.

## Alcance

Toda restauración, total o parcial, de PostgreSQL y MongoDB sobre producción, y las pruebas de restauración de POL-02.

## Regla

1. Ninguna restauración sobre producción se ejecuta sin una solicitud aprobada que indique el motivo, el respaldo elegido y los cambios que se perderán.
2. Antes de restaurar se conserva una copia del estado actual, con las bitácoras y la tabla de auditoría.
3. Antes de devolver el servicio se comprueba que el disparador de auditoría esté habilitado, que la configuración de registro sea la aprobada y que se hayan aplicado de nuevo las eliminaciones autorizadas después del respaldo.

El procedimiento técnico se definirá en la Unidad V.

## Responsable

- **Autoriza:** Gerencia Comercial, como propietaria, junto con el responsable de TI. Si se afecta la auditoría, también Auditoría interna.
- **Ejecuta:** el DBA.
- **Verifica** el resultado: Gerencia Comercial los datos y Auditoría interna los controles.

## Excepciones

Si el servicio está detenido y no se localiza al propietario, el responsable de TI puede autorizar la restauración. La copia previa solo se omite si el daño la hace imposible, y debe documentarse.

## Evidencia

- Comprobación de los controles, con el mismo contenido que `evidencias/E1-configuracion-registro.txt` y `evidencias/E3-disparadores.txt`.
- Solicitud con folio en `gobierno.solicitudes_cambio`.
- **Hoy no existe** ninguna restauración registrada, porque no se ha practicado.

## Revisión

Cada 12 meses, después de cada restauración real y al terminar la Unidad V.

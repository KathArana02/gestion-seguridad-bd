# POL-06 — Cambios en producción

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Estado:** propuesta, pendiente de aprobación.

## Objetivo

Evitar cambios sin autorización, sin prueba previa o sin posibilidad de demostrar quién los pidió, quién los aprobó y cuándo se hicieron.

## Alcance

Cambios de estructura, privilegios, configuración y correcciones manuales de datos en PostgreSQL y MongoDB del ambiente de producción.

**Ambiente:** conjunto separado de servidor, base de datos, configuración, cuentas y datos que se usa para un propósito. Se distinguen tres:

- **Desarrollo:** donde se construyen los cambios.
- **Pruebas:** donde se validan antes de publicarse.
- **Producción:** donde opera la organización con datos reales.

Son los tres valores que acepta la columna `ambiente` de `gobierno.solicitudes_cambio`.

## Regla

1. **Antes:** todo cambio tiene una solicitud con folio, probada en el ambiente de pruebas y aprobada por el Comité de cambios. Quien lo ejecuta no puede aprobarlo.
2. **Durante:** el cambio se ejecuta dentro de la ventana aprobada, con una cuenta individual y sin desactivar la bitácora ni la auditoría, salvo que la solicitud lo autorice de forma expresa.
3. **Después:** el DBA actualiza el diccionario y el catálogo. Auditoría interna compara cada mes la bitácora con las solicitudes; todo cambio sin folio es un hallazgo.

## Responsable

- **Solicita:** el área interesada.
- **Decide:** el Comité de cambios, con el visto bueno del propietario del dato.
- **Ejecuta:** el DBA.
- **Concilia:** Auditoría interna.

## Excepciones

Un cambio urgente para recuperar el servicio puede ejecutarse con autorización del responsable de TI. La solicitud se registra y se revisa en el Comité en un máximo de un día hábil. La urgencia no permite desactivar la auditoría.

## Evidencia

- Solicitudes en `gobierno.solicitudes_cambio` (ejemplo: CAM-2026-014).
- Sentencias en `evidencias/E5-bitacora-postgresql.log` (ejemplo: L179).
- Conciliación en `evidencias/06-conciliacion.md`.
- **Hoy no existen** el resultado de pruebas previas, las cuentas individuales de administrador ni las actas del Comité.
- En MongoDB Community **no existe** evidencia del autor de un cambio de privilegios (LAB-02, Actividad 7).

## Revisión

Cada 12 meses, o cuando una conciliación encuentre un cambio sin folio.

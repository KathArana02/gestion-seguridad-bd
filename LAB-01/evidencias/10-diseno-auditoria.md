# Actividad 10 — Diseño del registro de auditoría

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16
- **Scripts:** `sql/04-esquema-auditoria.sql` y `sql/05-funcion-disparador.sql`

**Requerimiento R1:** todo cambio en `clientes` debe conservar el valor anterior, el valor nuevo, el usuario, la aplicación, la IP y el momento.

## Justificación de cada campo

| Campo | Tipo | ¿Qué pregunta responde? | ¿Puede ser nulo? ¿Por qué? |
|---|---|---|---|
| id_evento | BIGSERIAL | ¿A qué evento me refiero? Permite citarlo y ordenarlo | No. Es la llave primaria |
| momento | TIMESTAMPTZ | ¿Cuándo? | No. Sin hora no hay cronología |
| usuario_sesion | TEXT | ¿Quién hizo el cambio? | No. Toda sesión tiene un rol autenticado |
| usuario_efectivo | TEXT | ¿Con qué privilegios se ejecutó? | No. Siempre hay un rol vigente |
| aplicacion | TEXT | ¿Desde qué aplicación? | Sí. El cliente puede no declararla |
| ip_cliente | INET | ¿Desde qué equipo? | Sí. Las conexiones por socket local no tienen IP |
| operacion | TEXT | ¿Qué ocurrió: alta, cambio o baja? | No. Sin ella no se interpreta el evento |
| id_cliente | BIGINT | ¿Sobre qué cliente? | Sí en la definición; el disparador siempre lo llena |
| valores_antes | JSONB | ¿Qué valor tenía el RFC antes? | Sí. Un INSERT no tiene valor anterior |
| valores_despues | JSONB | ¿Qué valor quedó? | Sí. Un DELETE no tiene valor nuevo |

## Resultado obtenido

La tabla `auditoria.cambios_clientes` se creó con sus diez columnas (bitácora, línea 68) en un esquema sin acceso para `PUBLIC` (líneas 66 y 67). El disparador `trg_auditoria_clientes` quedó habilitado, con `tgenabled = O` (línea 104).

Capturas: `capturas/23-sesion-terminada-y-tabla-auditoria.png` y `24-funcion-y-disparador.png`.

## Preguntas

**1. ¿Por qué `momento` usa TIMESTAMPTZ y no TIMESTAMP?**

Porque TIMESTAMPTZ representa un instante exacto, sin importar la zona horaria de quien escribe o consulta. Con TIMESTAMP no se sabría si una hora es UTC o local, y en Sinaloa eso significa 7 horas de diferencia.

**2. ¿Por qué se guarda el registro completo en JSONB y no solo la columna que cambió?**

Porque permite reconstruir el estado completo del cliente, sirve para cualquier columna sin modificar la función y conserva la historia aunque la tabla cambie de estructura. El costo es que ocupa más espacio.

**3. La tabla de auditoría también contendrá RFC. ¿Qué implica eso para su clasificación y su control de acceso?**

Debe tener al menos la misma clasificación que `clientes`: confidencial, con datos personales. Su acceso debe ser todavía más restringido, porque además guarda valores históricos y datos de clientes ya eliminados. Solo debe leerla auditoría o el personal autorizado.

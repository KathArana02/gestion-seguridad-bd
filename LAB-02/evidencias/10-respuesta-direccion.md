# Actividad 10 — Responder a Dirección

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## 1. ¿Quién cambió el RFC de María García?

| Cambio | Respuesta | Motivo |
|---|---|---|
| Actividad 2 | **No hay evidencia con esta edición** | El perfilador estaba apagado y la bitácora no registró la operación. Solo consta que `app_ventas` se conectó a las 02:08:16 UTC, lo que no prueba que hiciera el cambio |
| Actividad 3 | `app_ventas@comercial` | `system.profile` registró el `update` con su usuario |

El perfilador habría permitido saberlo también en la Actividad 2 si hubiera estado activo antes. No es posible recuperarlo después.

## 2. ¿Cuándo y desde qué aplicación?

| Cambio | Cuándo | Aplicación | Cliente |
|---|---|---|---|
| Actividad 2 | **No hay evidencia con esta edición** | **No hay evidencia con esta edición** | **No hay evidencia con esta edición** |
| Actividad 3 | 2026-12-17 02:10:19.014 UTC (19:10:19 del 16 de diciembre en Sinaloa) | app-ventas-web | 127.0.0.1 |

El nombre de la aplicación lo declara el cliente, por lo que es un indicio y no una prueba.

## 3. ¿Qué valor tenía antes?

**No hay evidencia con esta edición**, en ninguno de los dos cambios. El perfilador guarda la instrucción con el valor nuevo (`GAMA780912XYZ`), no el documento anterior.

La captura 04 muestra `GAMA780912GHI` porque consulté la colección a mano antes del primer cambio. No es un registro generado por el servidor y en un incidente real no existiría.

## 4. ¿Cambió alguien los privilegios de `app_ventas`?

**Sí cambiaron.** Las instantáneas muestran que entre las 02:17:17 y las 02:18:04 UTC se agregó el rol `dbAdmin` sobre `comercial`.

**Quién lo hizo: no hay evidencia con esta edición.** Ni el perfilador en nivel 2 ni la bitácora registraron `grantRolesToUser`. Durante la práctica lo ejecuté yo con la cuenta `admin`, pero el sistema no conservó ninguna prueba de ello.

## Resumen para Dirección

Podemos demostrar quién cambió el RFC en el segundo caso, no en el primero. No podemos recuperar el valor anterior en ninguno. Sabemos que los permisos de la aplicación cambiaron, pero no quién los cambió. Para cubrir este último punto se necesita una edición con auditoría nativa, o aceptar formalmente el riesgo con un control compensatorio.

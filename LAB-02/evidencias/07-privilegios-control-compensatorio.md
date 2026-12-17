# Actividad 7 — Cambios de privilegios: el límite más importante

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Búsqueda de evidencia del cambio

Con el perfilador en nivel 2 se otorgó un rol adicional:

```js
db.grantRolesToUser("app_ventas", [{ role: "dbAdmin", db: "comercial" }])
```

| Fuente | Búsqueda | Resultado |
|---|---|---|
| Perfilador | `"command.grantRolesToUser": { $exists: true }` | 0 |
| Bitácora de mongod | Eventos que contienen `grantRoles` | 0 |

**No hay evidencia con esta edición.** El perfilador sí estaba activo: registró otra operación de `admin` a las 02:17:41 UTC (`system-profile.json`), pero no el cambio de rol. La bitácora exportada tampoco contiene `grantRoles` ni `revokeRoles`.

## Control compensatorio: instantáneas de privilegios

| Momento (UTC) | Tomada por | Roles de `app_ventas` |
|---|---|---|
| 2026-12-17 02:17:17.112 | admin@admin | readWrite |
| 2026-12-17 02:18:04.440 | admin@admin | readWrite, **dbAdmin** |

| Pregunta | ¿La instantánea responde? |
|---|---|
| ¿Cambiaron los privilegios de `app_ventas`? | Sí |
| ¿Qué rol se agregó? | Sí, `dbAdmin` en `comercial` |
| ¿Quién lo agregó? | No. `tomada_por` indica quién tomó la instantánea, no quién cambió el rol |
| ¿Cuándo exactamente? | No, solo que ocurrió entre las 02:17:17 y las 02:18:04 UTC |

Al terminar se revocó el rol y se restableció el filtro de la Actividad 4.

Captura: `capturas/15-instantaneas-de-privilegios.png`.

## Por qué no equivale a auditoría

La instantánea **detecta** una diferencia entre dos momentos, pero no la **atribuye**. Si alguien otorga un rol, lo usa y lo retira entre dos instantáneas, no queda ninguna diferencia. Es un control compensatorio que reduce el riesgo, no un sustituto de la auditoría nativa.

**Precisión:** la línea 187 de la bitácora contiene el `createUser` del administrador, porque tardó 102 ms y superó el umbral `slowms` de 100 ms. Fue una coincidencia de desempeño y no un registro de seguridad: si hubiera tardado menos, no aparecería. No puede considerarse un mecanismo confiable para privilegios.

## Preguntas

**1. ¿Por qué un cambio de privilegios es uno de los eventos auditables más importantes?**

Porque abre la puerta a los demás. Quien obtiene un rol mayor puede leer, modificar o borrar datos que antes no podía, e incluso desactivar los registros.

**2. ¿Con qué frecuencia tomarías instantáneas? ¿Qué factores influyen?**

Cada hora de forma automática, y además antes y después de cualquier cambio autorizado. Influyen la sensibilidad de los datos, la frecuencia con que cambian los permisos, cuántos administradores hay y cuánto tiempo sin detectar un cambio puede aceptar la organización.

**3. ¿Quién debería poder escribir en `auditoria.instantaneas_privilegios`?**

Solo una cuenta de servicio dedicada, con permiso para insertar y sin permiso para modificar o borrar. Auditoría interna tendría lectura. Un administrador con rol `root` podría alterarla de todos modos, por lo que conviene enviar una copia a otro servidor.

**4. Redacta en tres líneas cómo comunicarías esta limitación a Dirección.**

> La edición actual de MongoDB no registra quién cambia los permisos de los usuarios.
> Podemos detectar que un permiso cambió comparando copias periódicas, pero no demostrar quién lo hizo ni la hora exacta.
> Si la empresa necesita esa prueba, debe evaluar MongoDB Enterprise o Atlas; mientras tanto, el riesgo debe aceptarse por escrito.

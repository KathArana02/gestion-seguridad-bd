# Actividad 5 — Accesos en la bitácora de mongod

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

```bash
mongosh "mongodb://app_ventas:incorrecta@127.0.0.1:27017/comercial" --quiet --eval "db.clientes.countDocuments()"
mongosh "mongodb://usuario_inexistente:x@127.0.0.1:27017/comercial" --quiet --eval "db.clientes.countDocuments()"
```

Los dos respondieron `MongoServerError: Authentication failed.`

## Resultado obtenido

| Hora UTC | id | ctx | Usuario | Cliente | result | Error | Línea |
|---|---|---|---|---|---|---|---|
| 02:14:36.488 | 5286307 | conn32 | app_ventas | 127.0.0.1:52336 | 18 | AuthenticationFailed: storedKey mismatch | 529 |
| 02:14:42.969 | 5286307 | conn34 | usuario_inexistente | 127.0.0.1:55634 | 11 | UserNotFound | 549 |
| 02:14:42.971 | 5286307 | conn34 | usuario_inexistente | 127.0.0.1:55634 | 11 | UserNotFound | 553 |

Último acceso correcto de la aplicación:

| Hora UTC | id | ctx | Cliente | result | Aplicación | Línea |
|---|---|---|---|---|---|---|
| 02:13:34.370 | 5286306 | conn30 | 127.0.0.1:47534 | 0 | app-ventas-web | 499 |

Capturas: `capturas/12-intentos-fallidos.png` y `13-accesos-en-bitacora.png`.

## Interpretación

Hubo **dos intentos fallidos**, aunque aparecen tres líneas. Las dos de `usuario_inexistente` pertenecen a la misma conexión (`conn34`): la primera tiene `isSpeculative: true` y la segunda `false`.

## Preguntas

**1. ¿Qué campo distingue un acceso fallido de uno exitoso?**

`attr.result`: vale `0` cuando es exitoso y otro número cuando falla. También cambian `msg` y el `id`: 5286306 para el éxito y 5286307 para el fallo.

**2. ¿Qué diferencia hay entre el error de contraseña incorrecta y el de usuario inexistente? ¿Por qué el cliente recibe el mismo mensaje en ambos casos?**

Con contraseña incorrecta el usuario existe, pero la clave no coincide (código 18). Con usuario inexistente no hay registro que comparar (código 11). El cliente recibe el mismo mensaje para que no pueda averiguar qué usuarios existen; el detalle queda solo para el administrador.

**3. ¿Por qué el nombre de la aplicación del intento fallido es `mongosh 2.14.4` y no `app-ventas-web`?**

Porque en esas cadenas de conexión no se indicó `appName` y `mongosh` usó su nombre por defecto. Este dato lo declara el cliente, así que sirve como indicio y no como prueba de identidad.

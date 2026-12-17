# Actividad 6 — Correlacionar un cambio de configuración con su autor

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Cambios encontrados

```js
bitacora().filter(e => e.msg === "Profiler settings changed")
  .map(e => ({ t: e.t, ctx: e.ctx, msg: e.msg, attr: e.attr }))
```

| Hora UTC | ctx | Base | Nivel anterior | Nivel nuevo | Línea |
|---|---|---|---|---|---|
| 02:09:48.074 | conn12 | comercial | 0 | 2 | 351 |
| 02:12:57.304 | conn12 | comercial | 2 | 0 | 447 |
| 02:13:10.895 | conn12 | comercial | 0 | 1, con filtro | 461 |

Ninguna de estas líneas indica el usuario.

## Autor de la conexión

```js
bitacora().filter(e => e.msg === "Successfully authenticated" && bitacora()
  .filter(p => p.msg === "Profiler settings changed").map(p => p.ctx).includes(e.ctx))
  .map(e => ({ t: e.t, ctx: e.ctx, user: e.attr.user, db: e.attr.db, client: e.attr.client }))
```

| Hora UTC | ctx | Usuario | Base | Cliente | Línea |
|---|---|---|---|---|---|
| 02:05:19.893 | conn12 | admin | admin | 127.0.0.1:57532 | 281 |

La consulta se adaptó para tomar el `ctx` automáticamente, en lugar de escribirlo a mano.

Captura: `capturas/14-cambios-del-perfilador-y-autor.png`.

## Preguntas

**1. ¿Qué usuario cambió la configuración del perfilador? ¿Qué dos eventos lo demuestran?**

`admin`. Lo demuestran el evento `Profiler settings changed` de `conn12` (líneas 351, 447 y 461) y el evento `Successfully authenticated` de la misma `conn12` con usuario `admin` (línea 281), que ocurrió antes.

**2. ¿Qué condición debe cumplirse para que esta correlación sea válida?**

Los dos eventos deben pertenecer al mismo periodo de ejecución del servidor, sin un reinicio entre ellos, porque los números de conexión vuelven a empezar. Además, la autenticación debe ser anterior al cambio y no debe haber otra autenticación en esa conexión entre ambos. En esta práctica los eventos ocurrieron entre las 02:05 y las 02:13 UTC, y el reinicio fue después, hacia las 02:24.

**3. ¿Por qué es relevante que quede registrado un cambio de configuración del propio mecanismo de registro?**

Porque quien quiera ocultar algo puede apagar el registro primero. Saber cuándo se apagó permite delimitar el periodo sin evidencia. Aquí, por ejemplo, el perfilador estuvo en nivel 0 entre las 02:12:57 y las 02:13:10 UTC.

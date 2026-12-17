# Actividad 4 — Reducir el volumen con un filtro

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

```js
db.setProfilingLevel(0)
db.system.profile.drop()        // true
db.setProfilingLevel(1, { filter: { op: { $in: ["insert", "update", "remove"] } } })
db.getProfilingStatus()
// was: 1, filter: { op: { '$in': [ 'insert', 'remove', 'update' ] } }
```

Después la aplicación ejecutó un `find` y un `updateOne` sobre el cliente 1.

## Resultado obtenido

`system.profile` contiene una sola operación:

| op | Usuario | Aplicación | Momento (UTC) | Cambio |
|---|---|---|---|---|
| update | app_ventas@comercial | app-ventas-web | 2026-12-17 02:13:34.370 | Teléfono del cliente 1 a `6670000000` |

La consulta no quedó registrada.

Capturas: `capturas/10-filtro.png` y `11-cambio-telefono.png`.

## Hallazgo adicional

Con el filtro activo, el mismo `update` también apareció en la bitácora de `mongod` (línea 495), como `Slow query` y con `durationMillis: 0`. Es consistente con la nota que muestra el servidor: cuando hay un filtro, `slowms` no se usa para el perfilado ni para esas líneas de la bitácora. La línea incluye el teléfono nuevo, así que el filtro también puede llevar datos personales a la bitácora.

## Preguntas

**1. ¿Qué perdiste de evidencia al aplicar el filtro? ¿Qué ganaste?**

Se perdieron las lecturas: ya no se sabe quién consultó datos. También se borró el contenido anterior de `system.profile`, por lo que fue necesario exportarlo antes. Se ganó menos volumen, menos ruido y más tiempo antes de que la colección de 1 MB sobrescriba lo más antiguo.

**2. ¿Qué filtro usarías si solo interesaran operaciones sobre la colección `clientes`?**

```js
db.setProfilingLevel(1, { filter: { ns: "comercial.clientes" } })
```

Y para registrar solo las modificaciones de esa colección:

```js
db.setProfilingLevel(1, { filter: { ns: "comercial.clientes", op: { $in: ["insert", "update", "remove"] } } })
```

Estos dos filtros son una propuesta y no se ejecutaron en la práctica.

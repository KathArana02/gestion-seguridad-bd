# Actividad 3 — Activar el perfilador y registrar operaciones

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

```js
db.setProfilingLevel(2)     // { was: 0, ... }  nivel anterior
db.getProfilingStatus()     // { was: 2, ... }  nivel vigente
```

```bash
mongosh "mongodb://app_ventas:<REDACTED>@127.0.0.1:27017/comercial?appName=app-ventas-web" --quiet --eval 'db.clientes.find({ ciudad: "Culiacán" }, { nombre: 1, ciudad: 1 }).toArray(); db.clientes.updateOne({ _id: 3 }, { $set: { rfc: "GAMA780912XYZ" } }); db.clientes.deleteOne({ _id: 2 });'
```

## Interpretación de los documentos

| # | op | Usuario | Cliente | Aplicación | Momento (UTC) | Qué hizo | Documentos afectados |
|---|---|---|---|---|---|---|---|
| 1 | query | app_ventas@comercial | 127.0.0.1 | app-ventas-web | 2026-12-17 02:10:19.007 | Consultó nombre y ciudad de los clientes de Culiacán | 3 devueltos, 5 examinados |
| 2 | update | app_ventas@comercial | 127.0.0.1 | app-ventas-web | 2026-12-17 02:10:19.014 | Cambió el RFC del cliente 3 a `GAMA780912XYZ` | 1 modificado |
| 3 | remove | app_ventas@comercial | 127.0.0.1 | app-ventas-web | 2026-12-17 02:10:19.021 | Eliminó al cliente 2 | 1 eliminado |

Las tres operaciones completas están en `evidencias/system-profile-actividad-3.json`, exportado antes de borrar la colección en la Actividad 4.

Capturas: `capturas/07-tres-operaciones-de-la-app.png`, `08-nivel-2.png` y `09-operaciones-perfiladas.png`.

## Preguntas

**1. ¿Puedes saber cuál era el RFC antes del cambio con la información de `system.profile`?**

No. Solo guarda la instrucción con el valor nuevo: `$set: { rfc: 'GAMA780912XYZ' }`.

**2. ¿Puedes saber qué datos tenía el documento eliminado?**

No. Solo se conserva el filtro `{ _id: 2 }`. Su nombre, correo y RFC no aparecen, a diferencia de la tabla de auditoría del LAB-01, que guardó el registro completo.

**3. A diferencia de `log_statement = 'mod'` en PostgreSQL, el nivel 2 sí registró la consulta. ¿Qué ventaja y qué riesgo tiene eso?**

Ventaja: permite saber quién leyó datos y con qué filtro. Riesgo: genera mucho volumen, afecta el rendimiento, llena más rápido la colección de 1 MB y puede guardar datos personales usados en los filtros.

**4. ¿Por qué el campo `user` incluye `@comercial`?**

Porque en MongoDB cada usuario pertenece a la base donde se creó, que es donde se autentica. `app_ventas@comercial` y un posible `app_ventas@admin` serían usuarios distintos.

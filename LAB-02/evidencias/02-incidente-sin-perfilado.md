# Actividad 2 — El incidente sin perfilado

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

El perfilador estaba apagado (`was: 0`). La aplicación cambió el RFC:

```bash
mongosh "mongodb://app_ventas:<REDACTED>@127.0.0.1:27017/comercial?appName=app-ventas-web" --quiet --eval 'db.clientes.updateOne({ _id: 3 }, { $set: { rfc: "GAMA780912XXX" } })'
```

Respondió `matchedCount: 1` y `modifiedCount: 1`.

## Búsqueda de evidencia

| Búsqueda | Resultado |
|---|---|
| `db.system.profile.countDocuments()` | 0 |
| Eventos de la bitácora con `GAMA780912XXX` | 0 |
| Eventos de la bitácora con `app-ventas-web` | 8, solo de conexión y acceso |

| Hora UTC | ctx | Mensaje |
|---|---|---|
| 02:08:16.971 | conn15 | client metadata |
| 02:08:16.971 | conn15 | Connection not authenticating |
| 02:08:16.981 | conn16 | client metadata |
| 02:08:16.996 | conn16 | Successfully authenticated |
| 02:08:17.190 | conn17 | client metadata |
| 02:08:17.191 | conn18 | client metadata |
| 02:08:17.212 | conn17 | Successfully authenticated |
| 02:08:17.213 | conn18 | Successfully authenticated |

Las horas UTC son del 17 de diciembre; en hora local de Sinaloa corresponden a las 19:08 del 16 de diciembre.

Capturas: `capturas/04-clientes-y-perfilador-apagado.png`, `05-cambio-rfc-sin-perfilado.png` y `06-bitacora-sin-la-operacion.png`.

## Interpretación

La bitácora demuestra que `app_ventas` entró, pero no contiene la operación. El cambio existe y el servidor no conservó qué se modificó.

## Preguntas

**1. ¿Puedes demostrar qué cambió? ¿Y quién se conectó a esa hora?**

Qué cambió, no. Quién se conectó, sí: `app_ventas`, desde 127.0.0.1 y con `app-ventas-web`, a las 02:08:16 UTC. Que haya estado conectada no prueba que hiciera el cambio.

**2. ¿Por qué mongosh abre varias conexiones para una sola instrucción? ¿Cuál es la que se autentica?**

El controlador mantiene una conexión para vigilar el estado del servidor y un grupo de conexiones para trabajar. `conn15` es la de vigilancia y no se autentica (`Connection not authenticating`). `conn16`, `conn17` y `conn18` son de trabajo y las tres se autenticaron.

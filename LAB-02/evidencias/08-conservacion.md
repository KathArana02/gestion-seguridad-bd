# Actividad 8 — Conservación: exportar antes de perder

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Archivos exportados antes de reiniciar

| Archivo | Contenido | SHA-256 |
|---|---|---|
| `system-profile.json` | Estado final del perfilador: 2 operaciones | `e47c28281b2051feda9f9d402149bbed7bae1d8e270ca820cb2c13f588144d48` |
| `system-profile-actividad-3.json` | `query`, `update` y `remove` de la Actividad 3 | `360160b33de7a1565ff6ab8cafe86e70069ac63ba0b58bbab7ab539a585b58b2` |
| `bitacora-mongod.log` | 324 eventos, de 02:00:56 a 02:20:29 UTC | `ab6832eba9807d1141d5205e6dd466d62e8163ccfedc5a6b4ae1662a12c6cc6e` |

Los hashes están en `evidencias/hashes.sha256`. Se calcularon dentro del contenedor y se comprobaron después de copiar los archivos.

La bitácora tiene 648 líneas porque cada evento va seguido de una línea vacía. Las referencias a "línea" en este laboratorio son números de línea del archivo.

En `system-profile.json` la segunda operación es una consulta de `admin` hecha mientras el perfilador estaba en nivel 2, durante la Actividad 7.

## Efecto del reinicio

```powershell
docker restart dba-u3-mongo
```

| Medición | Antes | Después |
|---|---|---|
| Nivel del perfilador | 1, con filtro | **0** |
| Documentos en `system.profile` | 2 | 2 |
| Eventos en `getLog` | 289 (324 al exportar) | **80** |

Capturas: `capturas/16-antes-de-reiniciar.png`, `17-exportacion-y-hashes.png` y `18-despues-de-reiniciar.png`.

## Interpretación

Las operaciones ya perfiladas sobrevivieron porque están en una colección. El nivel y el filtro se perdieron, así que desde el reinicio el servidor dejó de registrar operaciones sin avisar. La memoria de `getLog` se vació y empezó de nuevo.

La configuración permanente con `systemLog` y `operationProfiling` en el archivo de `mongod` no se aplicó, porque la guía la marca como opcional.

## Preguntas

**1. Menciona tres formas en que la evidencia del perfilador o de la bitácora puede perderse sin que nadie la borre deliberadamente.**

1. `system.profile` se llena y sobrescribe los documentos más antiguos.
2. El servidor se reinicia: se vacía `getLog` y el perfilador vuelve a nivel 0, por lo que lo siguiente no se registra.
3. Se superan los 1024 eventos que `getLog` conserva en memoria. Además, si se elimina el contenedor, se pierde la salida que guardaba Docker.

**2. ¿Por qué el tamaño de 1 MB de `system.profile` es un problema de conservación y no solo de espacio?**

Porque el límite no detiene el registro, sino que borra lo anterior. Con mucha actividad, la evidencia de un incidente puede durar minutos, y alguien podría generar operaciones a propósito para desplazarla.

**3. ¿Por qué `getLog` sirve para interpretar pero no para conservar?**

Porque es una vista de la memoria del servidor, limitada a 1024 eventos y que se vacía al reiniciar. Sirve para consultar lo reciente con facilidad; para conservar se necesita un archivo de bitácora y una copia fuera del servidor.

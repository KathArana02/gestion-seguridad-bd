# Actividades 16 y 17 — Exportación, cronología y respuestas a Dirección

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

# Actividad 16 — Exportar y conservar la bitácora

| Dato | Valor |
|---|---|
| Archivo | `evidencias/bitacora-lab01.log` |
| Origen | `log/postgresql-2026-12-16_225823.log` |
| Periodo cubierto | 22:58:23 a 23:44:29 UTC |
| Algoritmo | SHA-256 |
| Hash | `86D798BE9A35853D507E07890CAD7612EFB4BEB0A05541977F3382FE59620189` |

**El archivo se exportó con la contraseña sustituida.** La contraseña de `rol_temporal` se reemplazó por `<REDACTED>` antes de salir del servidor (línea 33). Una búsqueda posterior confirmó cero apariciones de la contraseña original.

La exportación se hizo dentro del contenedor y el archivo se copió con `docker cp`, para que PowerShell no cambiara su codificación:

```bash
psql -U postgres -d comercial -At -c "SELECT replace(pg_read_file(pg_current_logfile()), '<contraseña>', '<REDACTED>')" > /tmp/bitacora-lab01.log
```

```powershell
docker cp dba-u3-pg:/tmp/bitacora-lab01.log $HOME\LAB-01\evidencias\bitacora-lab01.log
Get-FileHash $HOME\LAB-01\evidencias\bitacora-lab01.log -Algorithm SHA256
```

Capturas: `capturas/32-exportacion-sin-secretos.png`, `33-configuracion-final.png` y `34-hash.png`.

## Preguntas

**1. Un resumen SHA-256, ¿impide que alguien modifique la bitácora? ¿Qué permite demostrar?**

No lo impide. Permite demostrar si el archivo es idéntico al que existía cuando se calculó el hash, porque cualquier cambio produce un resultado distinto. No demuestra quién lo modificó ni que el contenido fuera verdadero antes de calcularlo.

**2. ¿Dónde debería guardarse el hash para que sea útil como control de integridad?**

En un lugar distinto al del archivo y controlado por otra persona, por ejemplo auditoría interna. Si ambos están juntos, quien altere la bitácora también puede recalcular el hash. En esta entrega están juntos porque la práctica lo solicita; el historial del repositorio ayuda, pero no sustituye una custodia separada.

**3. ¿Qué riesgos tiene conservar la bitácora solo en el servidor que la produce?**

Se pierde si el servidor falla, se elimina el contenedor con sus datos o se depuran los archivos. También puede alterarla quien administre el servidor o un atacante que lo controle, justo quienes tendrían más interés en borrar su rastro.

**4. Propón durante cuánto tiempo conservarías esta bitácora y justifica tu criterio.**

Propongo **12 meses**: los 3 más recientes disponibles para consulta inmediata y el resto archivado con su hash. Así se cubre una revisión anual de auditoría y los incidentes que se descubren meses después, sin guardar datos personales de forma indefinida. Si existe una obligación fiscal o de protección de datos aplicable, el área jurídica debe confirmar el plazo.

# Actividad 17 — Cronología

Las horas de la bitácora están en UTC. La hora local de Sinaloa es 7 horas menos. "L" indica la línea de `bitacora-lab01.log` y "A" el `id_evento` de la auditoría.

| # | Hora UTC | Hora local | Usuario | Cliente | Tipo de evento | Qué ocurrió | ¿Exitoso? | Fuente |
|---|---|---|---|---|---|---|---|---|
| 1 | 22:58:23.849 | 15:58:23 | (servidor) | — | Configuración | Arranque del servidor con el colector activo | Sí | L1 a L6 |
| — | **Sin hora** | **Sin hora** | **No hay evidencia** | **No hay evidencia** | Datos | Primer cambio del RFC de María García (Actividad 3) | — | **Hueco de evidencia** |
| 2 | 23:16:38.731 | 16:16:38 | (servidor) | — | Configuración | Se activan conexiones, prefijo y `log_statement = ddl` | Sí | L11 a L16 |
| 3 | 23:20:26.202 | 16:20:26 | app_ventas | 127.0.0.1 | Acceso | Contraseña incorrecta | No | L19 a L21 |
| 4 | 23:20:36.620 | 16:20:36 | usuario_inexistente | 127.0.0.1 | Acceso | El rol no existe | No | L22 a L25 |
| 5 | 23:20:49.251 | 16:20:49 | app_ventas | 127.0.0.1 | Acceso | Entrada correcta desde `app-ventas-web` | Sí | L26 a L29 |
| 6 | 23:22:10.090 | 16:22:10 | postgres | local | Privilegio | REVOKE a `soporte_ana` y GRANT a `app_ventas` | Sí | L30 y L31 |
| 7 | 23:22:10.092 | 16:22:10 | postgres | local | Estructura | Se agrega la columna `segmento` | Sí | L32 |
| 8 | 23:22:25.503 | 16:22:25 | postgres | local | Privilegio | Se crea y elimina `rol_temporal`; su contraseña queda expuesta | Sí | L33 y L34 |
| 9 | 23:23:27.805 | 16:23:27 | app_ventas | 127.0.0.1 | Acceso | Sesión de 0.048 s; no se registró qué ejecutó | Sí | L37 a L40 |
| 10 | 23:25:13.653 | 16:25:13 | postgres | local | Configuración | `log_statement` cambia a `mod` | Sí | L41 a L43 |
| 11 | 23:25:39.054 | 16:25:39 | app_ventas | 127.0.0.1 | Datos | El teléfono del cliente 3 cambia a `6679990000` | Sí | L47 |
| 12 | 23:26:38.661 | 16:26:38 | soporte_ana | 127.0.0.1 | Error | Intenta borrar al cliente 5 | No | L52 a L54 |
| 13 | 23:26:51.793 | 16:26:51 | postgres | local | Error | Intenta eliminar el rol `soporte_ana` | No | L56 a L59 |
| 14 | 23:36:42.472 | 16:36:42 | postgres | local | Estructura | Se crea el disparador de auditoría | Sí | L104 |
| 15 | 23:38:00.263 | 16:38:00 | app_ventas | 127.0.0.1 | Datos | El RFC del cliente 3 cambia de `GAMA780912XYZ` a `GAMA780912ZZZ` | Sí | L110 y A1 |
| 16 | 23:38:09.193 | 16:38:09 | app_ventas | 127.0.0.1 | Error | Intenta leer la tabla de auditoría | No | L115 y L116 |
| 17 | 23:40:13.372 | 16:40:13 | postgres | local | Datos | Alta y baja del cliente Pedro Ruiz | Sí | L120 a L122, A2 y A3 |
| 18 | 23:41:21.288 | 16:41:21 | app_ventas | 127.0.0.1 | Error | Intenta borrar la auditoría y desactivar el disparador | No | L126 a L131 |
| 19 | 23:41:38.272 | 16:41:38 | postgres | local | Estructura | Desactiva el disparador | Sí | L133 |
| 20 | 23:41:38.311 | 16:41:38 | postgres | local | Datos | El RFC del cliente 3 cambia a `GAMA780912GHI` sin auditarse | Sí | L134 |
| 21 | 23:41:38.313 | 16:41:38 | postgres | local | Estructura | Reactiva el disparador | Sí | L135 |
| 22 | 23:43:01.393 | 16:43:01 | postgres | local | Datos | Cambio masivo de `segmento` en 5 clientes | Sí | L140 y auditoría |

El primer cambio del RFC se coloca después del evento 1 por el orden en que se realizó la práctica, no porque la bitácora lo demuestre.

# Respuestas a Dirección

**1. ¿Quién cambió el RFC?**

| Cambio | ¿Quién? | Evidencia |
|---|---|---|
| Actividad 3 | **No hay evidencia.** No se registraban conexiones ni sentencias | Ninguna |
| Actividad 7 | **No hay evidencia directa.** `app_ventas` tuvo una sesión a las 23:23:27 UTC, pero el nivel `ddl` no registró su UPDATE. La sesión por sí sola no prueba el cambio | L37 a L40 |
| Actividad 12 | `app_ventas`, desde 127.0.0.1, a las 23:38:00 UTC | L110 y A1 |
| Actividad 14 | `postgres`, desde una conexión local, a las 23:41:38 UTC, con la auditoría desactivada | L133 a L135 |

**2. ¿Quién cambió el teléfono?**

`app_ventas`, desde 127.0.0.1 con `app-ventas-web`, a las 23:25:39 UTC (L47). No hay evidencia del valor anterior, porque la tabla de auditoría todavía no existía.

**3. ¿Hubo intentos de acceso fallidos? ¿De qué usuarios y desde dónde?**

Sí, dos, ambos desde 127.0.0.1: `app_ventas` a las 23:20:26 UTC (L20) y `usuario_inexistente` a las 23:20:36 UTC (L23). Los dos son posteriores al primer cambio del RFC. De lo ocurrido antes de ese cambio no hay evidencia, porque las conexiones no se registraban.

**4. ¿Qué valor tenía el RFC antes de cada cambio?**

| Cambio | Valor anterior | Evidencia |
|---|---|---|
| Actividad 3 | **No hay evidencia** en la bitácora ni en la auditoría | Ninguna |
| Actividad 7 | **No hay evidencia** en la bitácora ni en la auditoría | Ninguna |
| Actividad 12 | `GAMA780912XYZ` | A1, `valores_antes` |
| Actividad 14 | No quedó registrado. Se **deduce** `GAMA780912ZZZ`, porque fue el último valor auditado y la bitácora no muestra otro cambio del RFC entre ambos | A1, `valores_despues`, y L111 a L134 |

**5. ¿Desde qué aplicación o equipo?**

El cambio de la Actividad 12 se hizo desde 127.0.0.1 con una sesión que se identificó como `app-ventas-web`. El nombre de la aplicación lo declara el cliente, así que es un indicio y no una prueba. Además, la evidencia identifica al **rol** `app_ventas`, no a la persona que lo usó.

# Conclusión

Con la configuración inicial, Dirección no habría podido responder ninguna pregunta sobre el primer cambio. Con la bitácora y la tabla de auditoría activas sí puede demostrarse el cambio de la Actividad 12 por completo. El de la Actividad 14 muestra que hacen falta las dos fuentes: la auditoría no lo vio, pero la bitácora sí.

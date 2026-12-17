# Actividad 9 — Sesiones activas con `pg_stat_activity`

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

Reporte simulado de 90 segundos:

```bash
psql "postgresql://soporte_ana:<REDACTED>@127.0.0.1/comercial?application_name=reporte-mensual" -c "SELECT pg_sleep(90)"
```

```sql
SELECT pid, usename, application_name, client_addr, backend_start, state, left(query, 30) AS query
FROM pg_stat_activity WHERE backend_type = 'client backend';
```

## Resultado obtenido

**Mientras el reporte se ejecutaba:**

| pid | usename | application_name | client_addr | backend_start | state | query |
|---|---|---|---|---|---|---|
| 116 | postgres | psql | | 2026-12-16 23:18:49.101722+00 | active | SELECT pid, usename, applicati |
| 160 | soporte_ana | reporte-mensual | 127.0.0.1 | 2026-12-16 23:27:57.670019+00 | active | SELECT pg_sleep(90) |

**Después de que terminó:** solo quedó la sesión 116 de `postgres`.

**Bitácora del PID 160:**

```text
60 | 23:27:57.670 UTC [160] ... connection received: host=127.0.0.1 port=35404
61 | 23:27:57.679 UTC [160] user=soporte_ana ... connection authenticated: identity="soporte_ana" method=scram-sha-256
62 | 23:27:57.679 UTC [160] user=soporte_ana ... connection authorized: ... application_name=reporte-mensual
65 | 23:29:27.755 UTC [160] user=soporte_ana ... disconnection: session time: 0:01:30.085
```

Capturas: `capturas/22-sesiones-activas.png` y `23-sesion-terminada-y-tabla-auditoria.png`.

## Interpretación

`pg_stat_activity` mostró qué hacía la sesión mientras existía, incluida la consulta. Al terminar, la fila desapareció. La bitácora conserva el inicio, el fin y la duración, pero no la consulta, porque era un `SELECT` y el nivel `mod` no registra lecturas.

## Preguntas

**1. ¿Qué columna permite relacionar una sesión con sus líneas de bitácora?**

`pid`, que corresponde al número entre corchetes (`%p`) del prefijo. Conviene combinarlo con la hora, porque el sistema puede reutilizar los números de proceso.

**2. Después de que termina el reporte, ¿qué fuente conserva evidencia de que existió?**

La bitácora, en las líneas 60 a 62 y 65.

**3. ¿Por qué `client_addr` aparece vacío en la sesión del administrador?**

Porque entró por el socket local del servidor y no por red, así que no hay dirección IP. En la bitácora esa sesión aparece como `client=[local]`.

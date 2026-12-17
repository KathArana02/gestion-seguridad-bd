# Actividad 7 — Modificaciones de datos: `ddl` frente a `mod`

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Con `log_statement = 'ddl'`

```bash
psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET rfc = 'GAMA780912XYZ' WHERE id = 3"
```

El cliente respondió `UPDATE 1`, pero la bitácora solo contiene la sesión:

```text
38 | 23:23:27.805 UTC [139] user=app_ventas ... connection authenticated: identity="app_ventas" method=scram-sha-256
39 | 23:23:27.805 UTC [139] user=app_ventas ... connection authorized: ... application_name=app-ventas-web
40 | 23:23:27.846 UTC [139] user=app_ventas ... disconnection: session time: 0:00:00.048
```

**El UPDATE no aparece.**

## Con `log_statement = 'mod'`

```sql
ALTER SYSTEM SET log_statement = 'mod';
SELECT pg_reload_conf();
```

```bash
psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET telefono = '6679990000' WHERE id = 3" -c "SELECT nombre, rfc FROM clientes WHERE id = 3"
```

```text
41 | 23:25:13.609 UTC [116] user=postgres ... statement: ALTER SYSTEM SET log_statement = 'mod';
43 | 23:25:13.653 UTC [1] ... parameter "log_statement" changed to "mod"
47 | 23:25:39.054 UTC [149] user=app_ventas db=comercial app=app-ventas-web client=127.0.0.1 LOG:  statement: UPDATE clientes SET telefono = '6679990000' WHERE id = 3
```

Capturas: `capturas/17-update-con-ddl.png`, `18-cambio-telefono.png` y `19-update-con-mod.png`.

## Interpretación

| Evento | Con `ddl` | Con `mod` |
|---|---|---|
| Conexión y desconexión | Sí (por `log_connections`) | Sí |
| `UPDATE` | No | Sí |
| `SELECT` | No | No |
| Valor anterior del dato | No | No |

La línea 47 responde quién, cuándo, desde dónde, con qué aplicación y qué sentencia. El `SELECT` que leyó el RFC en esa misma sesión no quedó registrado.

## Preguntas

**1. ¿Qué nivel habría registrado la lectura del RFC? ¿Qué costo tendría en un servidor con miles de consultas por minuto?**

`all`. Generaría al menos una línea por consulta, es decir, miles por minuto. Aumentaría el uso de disco y la escritura, haría más difícil encontrar los eventos importantes y guardaría en la bitácora los datos personales que aparezcan dentro de las consultas.

**2. ¿Qué le falta a esta bitácora para revertir el cambio con certeza?**

El valor anterior. Se sabe que el teléfono pasó a `6679990000`, pero no cuál tenía antes. Eso lo resuelve la tabla de auditoría de la Parte B.

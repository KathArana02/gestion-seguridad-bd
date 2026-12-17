# Actividad 4 — Configurar la bitácora

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16
- **Script:** `sql/02-configuracion-bitacora.sql`

## Comandos ejecutados

```sql
ALTER SYSTEM SET log_rotation_age = 0;
ALTER SYSTEM SET log_connections = on;
ALTER SYSTEM SET log_disconnections = on;
ALTER SYSTEM SET log_line_prefix = '%m [%p] user=%u db=%d app=%a client=%h ';
ALTER SYSTEM SET log_statement = 'ddl';
SELECT pg_reload_conf();
```

**Ajuste adicional a la guía:** `log_rotation_age = 0`. Por defecto el archivo rota cada día a medianoche UTC, que equivale a las 17:00 hora local. Como la vista `dba.bitacora` solo lee el archivo vigente, la rotación habría ocultado los eventos anteriores a mitad de la práctica. En producción este valor no sería adecuado, porque el archivo dejaría de rotar por tiempo.

## Resultado obtenido

Valores leídos en una sesión nueva:

| name | setting | source |
|---|---|---|
| log_connections | on | configuration file |
| log_disconnections | on | configuration file |
| log_line_prefix | %m [%p] user=%u db=%d app=%a client=%h | configuration file |
| log_rotation_age | 0 | configuration file |
| log_statement | ddl | configuration file |

Todos provienen de `/var/lib/postgresql/data/postgresql.auto.conf`.

Líneas 11 a 18 de la bitácora:

```text
11 | 23:16:38.728 UTC [1] LOG:  received SIGHUP, reloading configuration files
12 | 23:16:38.730 UTC [1] LOG:  parameter "log_rotation_age" changed to "0"
13 | 23:16:38.730 UTC [1] LOG:  parameter "log_connections" changed to "on"
14 | 23:16:38.730 UTC [1] LOG:  parameter "log_disconnections" changed to "on"
15 | 23:16:38.731 UTC [1] user= db= app= client= LOG:  parameter "log_line_prefix" changed to "..."
16 | 23:16:38.731 UTC [1] user= db= app= client= LOG:  parameter "log_statement" changed to "ddl"
17 | 23:18:49.102 UTC [116] ... client=[local] LOG:  connection received: host=[local]
18 | 23:18:49.103 UTC [116] user=postgres db=comercial ... LOG:  connection authorized: user=postgres database=comercial application_name=psql
```

Capturas: `capturas/11-bitacora-configurada.png`, `12-cambios-registrados.png` y `13-configuracion-sesion-nueva.png`.

## Interpretación

- Los cinco cambios quedaron registrados por el proceso principal (PID 1).
- Las sentencias `ALTER SYSTEM` no aparecen, porque cuando se ejecutaron `log_statement` todavía valía `none`.
- En la sesión que ya estaba abierta, `log_connections` y `log_disconnections` seguían mostrando `off` (captura 12), aunque la bitácora ya indicaba el cambio a `on`. Al abrir una sesión nueva mostraron `on` (captura 13). Estos dos parámetros se fijan al iniciar cada sesión y no cambian en las que ya existen.
- A partir de la línea 17 ya se registran las conexiones, incluida la de administrador.

## Preguntas

**1. ¿Por qué el proceso que registra el cambio es el principal y no tu sesión?**

Porque mi sesión solo escribe el valor en `postgresql.auto.conf` y pide la recarga con `pg_reload_conf()`. El proceso principal recibe la señal SIGHUP, relee la configuración y la comunica a los demás procesos, así que es él quien registra qué parámetro cambió.

**2. ¿Qué pasaría si alguien ejecutara `ALTER SYSTEM SET log_statement = 'none'`? ¿Quedaría rastro?**

Sí. Como el nivel vigente registra esas sentencias, quedaría la línea `statement: ALTER SYSTEM SET log_statement = 'none'` con el usuario y la hora. Después de la recarga también quedaría `parameter "log_statement" changed to "none"`. Lo que ya no se registraría son las sentencias posteriores, y ese hueco sería en sí mismo un hallazgo.

**3. ¿Por qué no se recomienda editar `postgresql.auto.conf` a mano?**

Porque `ALTER SYSTEM` administra ese archivo y lo reescribe, de modo que los cambios manuales pueden perderse. Además, un error de escritura podría impedir que el servidor arranque, mientras que `ALTER SYSTEM` valida el valor antes de guardarlo.

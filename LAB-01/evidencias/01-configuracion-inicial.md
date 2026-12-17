# Actividad 1 — Configuración de registro por defecto

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16
- **Servidor:** PostgreSQL 16.16 en contenedor Docker (`dba-u3-pg`, imagen `postgres:16`)

## Identificación del servidor (sección 6.3)

| Dato | Valor |
|---|---|
| Versión | PostgreSQL 16.16 (Debian 16.16-1.pgdg13+1), 64-bit |
| `data_directory` | `/var/lib/postgresql/data` |
| `config_file` | `/var/lib/postgresql/data/postgresql.conf` |
| `hba_file` | `/var/lib/postgresql/data/pg_hba.conf` |

## Reglas de autenticación (sección 6.4)

| Línea | Tipo | Dirección | Antes | Después |
|---|---|---|---|---|
| 117 | local | (socket) | trust | trust |
| 119 | host | 127.0.0.1 | trust | scram-sha-256 |
| 121 | host | ::1 | trust | scram-sha-256 |
| 128 | host | all | scram-sha-256 | scram-sha-256 |

**¿Por qué una regla `trust` afecta lo que la bitácora puede demostrar sobre la identidad del usuario?**

Porque con `trust` el servidor acepta el nombre de usuario que declara el cliente sin pedirle ninguna prueba. La bitácora diría que entró `app_ventas`, pero cualquiera pudo escribir ese nombre. Además, nunca habría accesos fallidos por contraseña. Con `scram-sha-256`, el registro al menos demuestra que quien entró conocía la contraseña de ese rol.

## Comando ejecutado

```sql
SELECT name, setting, source FROM pg_settings
WHERE name IN ('log_destination', 'logging_collector', 'log_directory', 'log_filename',
'log_connections', 'log_disconnections', 'log_line_prefix',
'log_statement', 'log_min_error_statement', 'log_timezone') ORDER BY name;
```

## Resultado obtenido

| name | setting | source |
|---|---|---|
| log_connections | off | default |
| log_destination | stderr | default |
| log_directory | log | default |
| log_disconnections | off | default |
| log_filename | postgresql-%Y-%m-%d_%H%M%S.log | default |
| logging_collector | off | default |
| log_line_prefix | %m [%p] | default |
| log_min_error_statement | error | default |
| log_statement | none | default |
| log_timezone | Etc/UTC | configuration file |

Capturas: `capturas/02-servidor.png` a `capturas/04-reglas-despues.png` y `capturas/06-configuracion-inicial.png`.

## Preguntas

**1. Con esta configuración, ¿se registra quién se conecta?**

No. `log_connections` y `log_disconnections` están en `off`, así que una conexión exitosa no deja rastro.

**2. ¿Se registran las sentencias UPDATE?**

No. `log_statement` vale `none`. Solo se registraría un UPDATE que provocara un error, porque `log_min_error_statement` vale `error`.

**3. ¿La línea de bitácora incluye el usuario o la dirección IP del cliente?**

No. El prefijo `%m [%p]` solo incluye la fecha y hora y el número de proceso. Faltan `%u` (usuario), `%d` (base de datos), `%a` (aplicación) y `%h` (cliente).

**4. ¿En qué zona horaria se registran los eventos? ¿Por qué importa al reconstruir una cronología?**

En UTC (`Etc/UTC`), que está 7 horas adelante de la hora local de Sinaloa. Importa porque, si se comparan fuentes con zonas distintas sin convertirlas, los eventos quedan en un orden equivocado o incluso en otro día. Por ejemplo, las 22:58 UTC de la bitácora corresponden a las 15:58 locales.

**5. Con `logging_collector = off`, ¿quién decide dónde termina la bitácora?**

El mecanismo de despliegue. PostgreSQL solo escribe en la salida de error (`stderr`). En este caso Docker la recibe y se consulta con `docker logs`; si el contenedor se elimina, esa bitácora se pierde.

## Interpretación

La configuración por defecto no permite saber quién se conectó ni qué modificó. El servidor funciona, pero no genera evidencia.

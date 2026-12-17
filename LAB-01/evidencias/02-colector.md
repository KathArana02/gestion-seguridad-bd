# Actividad 2 — Que el servidor administre su propia bitácora

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16
- **Script:** `sql/01-colector-y-vista.sql`

## Comandos ejecutados

```sql
ALTER SYSTEM SET logging_collector = on;
```

```powershell
docker restart dba-u3-pg
```

```sql
SELECT name, setting, source FROM pg_settings WHERE name = 'logging_collector';
SELECT pg_current_logfile();
```

## Resultado obtenido

| name | setting | source |
|---|---|---|
| logging_collector | on | configuration file |

Archivo vigente: `log/postgresql-2026-12-16_225823.log`

Primeras líneas leídas con la vista `dba.bitacora`:

```text
1 | 2026-12-16 22:58:23.849 UTC [1] LOG:  starting PostgreSQL 16.16 (Debian 16.16-1.pgdg13+1) on x86_64-pc-linux-gnu, ...
2 | 2026-12-16 22:58:23.851 UTC [1] LOG:  listening on IPv4 address "0.0.0.0", port 5432
3 | 2026-12-16 22:58:23.851 UTC [1] LOG:  listening on IPv6 address "::", port 5432
4 | 2026-12-16 22:58:23.860 UTC [1] LOG:  listening on Unix socket "/var/run/postgresql/.s.PGSQL.5432"
5 | 2026-12-16 22:58:23.873 UTC [31] LOG:  database system was shut down at 2026-12-16 22:58:22 UTC
6 | 2026-12-16 22:58:23.886 UTC [1] LOG:  database system is ready to accept connections
```

Capturas: `capturas/07-colector-activo.png` y `capturas/08-vista-bitacora.png`.

## Interpretación

El servidor ya guarda su bitácora en un archivo propio y puede leerse con SQL. Las seis líneas muestran el apagado y el arranque provocados por el reinicio. Todavía no aparecen conexiones ni sentencias, porque esos parámetros siguen apagados.

## Preguntas

**1. ¿Por qué `logging_collector` requiere reinicio y `log_statement` solo recarga?**

El colector es un proceso que el servidor crea al arrancar y que captura la salida de error de todos los demás procesos, por lo que esa conexión debe existir desde el inicio. `log_statement` es solo un valor que cada proceso consulta para decidir qué escribe, así que puede cambiar con el servidor en marcha.

**2. ¿Qué ventaja tiene que la bitácora se lea con SQL? ¿Qué riesgo introduce?**

Ventaja: funciona igual en cualquier despliegue y permite filtrar y ordenar sin entrar al sistema operativo ni al contenedor. Riesgo: quien tenga privilegios de superusuario en la base puede leer toda la bitácora, que puede contener contraseñas o datos personales. Además, `pg_read_file` permite leer otros archivos del servidor, no solo la bitácora.

**3. ¿Quién debería poder consultar `dba.bitacora`?**

Solo el DBA y el personal autorizado de auditoría o seguridad. No deben tener acceso la aplicación de ventas, soporte ni los usuarios generales. Por eso se retiraron los permisos de `PUBLIC` sobre el esquema `dba`.

# Actividad 8 — Errores y operaciones rechazadas

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

```bash
psql "postgresql://soporte_ana:<REDACTED>@127.0.0.1/comercial" -c "DELETE FROM clientes WHERE id = 5"
```

```text
ERROR:  permission denied for table clientes
```

```sql
DROP ROLE soporte_ana;
```

```text
ERROR:  role "soporte_ana" cannot be dropped because some objects depend on it
DETAIL:  privileges for table clientes
```

Búsqueda en la bitácora:

```sql
SELECT linea FROM dba.bitacora
WHERE linea ~ '(ERROR|STATEMENT|DETAIL):\s+(permission|privileges|role|DELETE|DROP)'
ORDER BY num;
```

Se usó `\s+` en lugar de un solo espacio, porque la bitácora escribe dos espacios después de los dos puntos.

## Resultado obtenido

```text
53 | 23:26:38.661 UTC [154] user=soporte_ana ... client=127.0.0.1 ERROR:  permission denied for table clientes
54 | 23:26:38.661 UTC [154] user=soporte_ana ... client=127.0.0.1 STATEMENT:  DELETE FROM clientes WHERE id = 5
57 | 23:26:51.793 UTC [116] user=postgres ... client=[local] ERROR:  role "soporte_ana" cannot be dropped because some objects depend on it
58 | 23:26:51.793 UTC [116] user=postgres ... client=[local] DETAIL:  privileges for table clientes
59 | 23:26:51.793 UTC [116] user=postgres ... client=[local] STATEMENT:  DROP ROLE soporte_ana;
```

Capturas: `capturas/20-borrado-rechazado.png` y `21-errores-en-bitacora.png`.

## Interpretación

Los dos intentos fallaron y los dos dejaron evidencia del usuario, la hora, el origen y la sentencia exacta. Las líneas `STATEMENT` aparecen por `log_min_error_statement = error`, sin depender del nivel de `log_statement`.

## Preguntas

**1. ¿El intento de `soporte_ana` causó algún daño? ¿Por qué debe auditarse de todos modos?**

No, el registro 5 sigue en la tabla. Debe auditarse porque muestra que alguien con esa cuenta intentó algo fuera de sus funciones. Puede ser un error, una necesidad de permiso no atendida, una cuenta comprometida o un intento de abuso. Si se repite, es una señal temprana.

**2. ¿Qué diferencia hay entre un error de autorización y uno de autenticación?**

En la autenticación (Actividad 5) el servidor no acepta la identidad y la sesión no llega a abrirse: `FATAL`. En la autorización (esta actividad) la identidad ya se comprobó y la sesión existe, pero el rol no tiene permiso para esa operación: `ERROR`.

**3. ¿Qué indica el error de `DROP ROLE` sobre el orden correcto para dar de baja a un usuario?**

Que primero se bloquea el acceso (`ALTER ROLE ... NOLOGIN`), después se revocan sus privilegios y se reasignan los objetos que posea, y solo al final se elimina el rol.

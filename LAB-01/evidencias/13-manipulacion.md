# Actividad 14 — Intentar manipular la auditoría

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Desde la aplicación

```bash
psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "DELETE FROM auditoria.cambios_clientes" -c "ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes"
```

```text
ERROR:  permission denied for schema auditoria
ERROR:  must be owner of table clientes
```

## Desde el administrador

```sql
ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;
UPDATE clientes SET rfc = 'GAMA780912GHI' WHERE id = 3;
ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes;
SELECT count(*) FROM auditoria.cambios_clientes;
```

Las tres sentencias funcionaron y el conteo siguió en **3**: el cambio no quedó en la auditoría.

## Resultado en la bitácora

```text
129 | 23:41:21.288 UTC [215] user=app_ventas ... client=127.0.0.1 statement: ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes
130 | 23:41:21.289 UTC [215] user=app_ventas ... client=127.0.0.1 ERROR:  must be owner of table clientes
133 | 23:41:38.272 UTC [116] user=postgres ... client=[local] statement: ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;
134 | 23:41:38.311 UTC [116] user=postgres ... client=[local] statement: UPDATE clientes SET rfc = 'GAMA780912GHI' WHERE id = 3;
135 | 23:41:38.313 UTC [116] user=postgres ... client=[local] statement: ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes;
```

Capturas: `capturas/28-app-intenta-manipular.png` y `29-admin-desactiva-disparador.png`.

## Interpretación

La línea 129 muestra que la sentencia se registra antes de ejecutarse; la línea 130 demuestra que falló. Por eso no basta con ver la sentencia: hay que revisar si después hay un error con el mismo PID.

Las líneas 133 a 135 demuestran que `postgres` desactivó la auditoría, cambió el RFC y la reactivó en menos de una décima de segundo.

## Preguntas

**1. ¿Qué evidencia permite detectar que hubo un cambio sin auditar?**

La bitácora: un `DISABLE TRIGGER` seguido de un `UPDATE` y un `ENABLE TRIGGER` del mismo PID, sin una fila correspondiente en `auditoria.cambios_clientes`. Comparar ambas fuentes revela el hueco.

**2. ¿Qué control administrativo (no técnico) reduciría este riesgo?**

Exigir una solicitud aprobada por otra persona para desactivar el disparador y que un área distinta al DBA revise periódicamente la bitácora y la compare con esas solicitudes.

**3. Relaciona esta actividad con el principio de separación de funciones de la Unidad II.**

Aquí la misma cuenta modifica los datos y controla el mecanismo que la vigila, así que puede ocultar sus cambios en la auditoría. La separación de funciones pide que quien opera la base no custodie la evidencia. En la práctica, la bitácora debería enviarse a un sistema externo administrado por otra área, porque quien controla el servidor también podría alterar sus archivos.

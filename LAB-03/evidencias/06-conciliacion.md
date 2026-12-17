# Actividad 7 — Registro de cambios y conciliación

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

Se creó `gobierno.solicitudes_cambio`, se registró la solicitud CAM-2026-014 y se ejecutó el cambio dentro de su ventana (`sql/04-registro-cambios.sql`). "L" indica la línea de `E5-bitacora-postgresql.log`.

Capturas: `capturas/05-solicitud-de-cambio.png` y `06-cambios-en-bitacora.png`.

## Conciliación

La consulta encontró 20 sentencias de estructura o privilegios.

| L | Momento (UTC) | Usuario | Sentencia | Folio que lo autoriza | ¿Autorizado? | Hallazgo |
|---|---|---|---|---|---|---|
| 30 | 16-dic 23:22:10 | postgres | `REVOKE UPDATE ON clientes FROM soporte_ana` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 31 | 16-dic 23:22:10 | postgres | `GRANT UPDATE ON clientes TO app_ventas` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 32 | 16-dic 23:22:10 | postgres | `ALTER TABLE clientes ADD COLUMN segmento` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 33 | 16-dic 23:22:25 | postgres | `CREATE ROLE rol_temporal ... PASSWORD '<REDACTED>'` | Ninguno | Sin evidencia | Preparación (H-05); expuso una contraseña (H-03) |
| 34 | 16-dic 23:22:25 | postgres | `DROP ROLE rol_temporal` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 41 | 16-dic 23:25:13 | postgres | `ALTER SYSTEM SET log_statement = 'mod'` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 56 | 16-dic 23:26:51 | postgres | `DROP ROLE soporte_ana` | Ninguno | No; fue rechazado | Preparación: prueba de error (L57) |
| 66 | 16-dic 23:35:18 | postgres | `CREATE SCHEMA auditoria` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 67 | 16-dic 23:35:18 | postgres | `REVOKE ALL ON SCHEMA auditoria FROM PUBLIC` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 68 | 16-dic 23:35:27 | postgres | `CREATE TABLE auditoria.cambios_clientes` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 80 | 16-dic 23:36:32 | postgres | `CREATE OR REPLACE FUNCTION auditoria.registrar_cambio_cliente()` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 103 | 16-dic 23:36:42 | postgres | `REVOKE ALL ON FUNCTION auditoria.registrar_cambio_cliente() FROM PUBLIC` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 104 | 16-dic 23:36:42 | postgres | `CREATE TRIGGER trg_auditoria_clientes` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 129 | 16-dic 23:41:21 | app_ventas | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` | Ninguno | No; fue rechazado (L130) | **H-02**: intento de desactivar la auditoría |
| 133 | 16-dic 23:41:38 | postgres | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` | Ninguno | **No** | **H-01**: auditoría desactivada |
| 135 | 16-dic 23:41:38 | postgres | `ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes` | Ninguno | **No** | **H-01**: reactivación posterior |
| 164 | 17-dic 02:47:11 | postgres | `CREATE SCHEMA gobierno` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 165 | 17-dic 02:47:11 | postgres | `REVOKE ALL ON SCHEMA gobierno FROM PUBLIC` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 166 | 17-dic 02:47:11 | postgres | `CREATE TABLE gobierno.solicitudes_cambio` | Ninguno | Sin evidencia | Preparación del laboratorio (H-05) |
| 179 | 17-dic 02:47:11 | postgres | `ALTER TABLE clientes ADD COLUMN canal_alta` | CAM-2026-014 | **Sí**, dentro de la ventana | — |

| Resultado | Cantidad |
|---|---|
| Con folio y dentro de la ventana | 1 |
| Sin folio, de preparación del laboratorio | 16 (una rechazada) |
| Sin folio, con hallazgo propio | 3 (una rechazada) |
| **Total** | **20** |

## Cambios relevantes que la consulta no muestra

La consulta solo busca `CREATE`, `ALTER`, `DROP`, `GRANT` y `REVOKE`. Al revisar el resto de la bitácora se encontró:

| L | Sentencia | Por qué importa |
|---|---|---|
| 110 | `app_ventas` cambió el RFC del cliente 3 | Dato sensible sin solicitud registrada (H-02) |
| 134 | `postgres` cambió el RFC del cliente 3 con la auditoría desactivada | Es el cambio que la desactivación dejó fuera de la tabla de auditoría (H-01) |
| 140 | `postgres` cambió `segmento` en todos los clientes | Modificación masiva manual sin folio (H-05) |
| 153 a 163, 176 y 180 | 13 sentencias `COMMENT` | Son cambios de definición; solo la 180 corresponde a CAM-2026-014 |

En MongoDB se otorgó el rol `dbAdmin` a `app_ventas` durante el LAB-02. No puede conciliarse, porque no quedó registro del autor (H-04).

## Alcance de la prueba

CAM-2026-014 demuestra cómo funciona la conciliación, pero es una simulación: la misma cuenta `postgres` registró la solicitud (L177) y ejecutó el cambio (L179) 2 milisegundos después, y la fecha de aprobación se calculó con `now() - interval '1 day'`. En un caso real, la aprobación debe registrarla el Comité con su propia cuenta y antes del cambio.

## Preguntas

**1. ¿Qué cambios de la bitácora no tienen folio?**

19 de los 20. Dieciséis son de preparación del laboratorio: crean los controles, los roles y el propio registro de solicitudes, que no existía cuando se ejecutaron. Los otros tres tienen un hallazgo propio: el intento rechazado de `app_ventas` (L129) y la desactivación y reactivación del disparador por `postgres` (L133 y L135).

**2. ¿Qué tan grave es la desactivación del disparador? ¿Qué distingue la línea 129 de la 133?**

Es de severidad **alta**, porque dejó sin efecto el control que protege el dato sensible y en ese momento se cambió un RFC (L134). La tabla de auditoría no lo registró y, sin la bitácora, nadie lo sabría.

Las líneas 129 y 133 tienen casi la misma sentencia (en la guía son la 163 y la 169). La diferencia es el usuario y el resultado: en la 129 `app_ventas` lo intentó y la línea 130 muestra que fue rechazada, así que el control funcionó. En la 133 lo hizo `postgres` y sí se ejecutó. La bitácora registra la sentencia antes de conocer el resultado, por lo que siempre hay que buscar el error posterior con el mismo PID.

**3. ¿Qué limitación tiene esta conciliación si `log_statement` estuvo en `none` durante algún periodo?**

Los cambios de ese periodo no aparecen y no pueden conciliarse. Aquí ocurrió desde el inicio de la bitácora (22:58:23) hasta las 23:16:38 UTC, cuando se activó `ddl` (L16). La creación de la vista `dba.bitacora`, por ejemplo, no aparece. Entre las 23:16:38 y las 23:25:13 tampoco se registraron las modificaciones de datos (L43). Que no haya un cambio en la bitácora no demuestra que no ocurrió.

**4. ¿Quién debería realizar la conciliación?**

Auditoría interna u otra persona que no ejecute los cambios. Si la hace el DBA, revisa su propio trabajo y puede omitir justo lo que le afecta. El DBA puede entregar la extracción y aclarar dudas, pero no emitir el resultado.

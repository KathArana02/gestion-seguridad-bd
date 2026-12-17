# Informe — LAB-01: Bitácoras y auditoría del dato en PostgreSQL

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Materia:** Gestión de Seguridad y Desempeño de Bases de Datos
- **Unidad:** III — Auditoría, trazabilidad y gobierno práctico de datos
- **Fecha de ejecución:** 16 de diciembre de 2026

`evidencias/bitacora-lab01.log`.

## 1. Despliegue y situación inicial

Se usó PostgreSQL 16.16 en un contenedor Docker llamado `dba-u3-pg`, creado con la imagen oficial `postgres:16` y un volumen para conservar los datos. Las sesiones de usuario se abrieron desde una terminal dentro del contenedor, por lo que aparecen con la dirección 127.0.0.1.

Antes de empezar se cambió la regla de acceso de 127.0.0.1 y `::1` de `trust` a `scram-sha-256`. Con `trust` cualquiera podía entrar sin contraseña y la identidad registrada no habría tenido valor.

Por defecto, el servidor no registraba conexiones ni sentencias, y el prefijo de cada línea no incluía usuario ni dirección. Al modificar el RFC de María García, la búsqueda en la bitácora devolvió cero filas. Por eso no era posible decirle a Dirección quién hizo el cambio, cuándo ni desde dónde.

## 2. Configuración aplicada

| Parámetro | Valor | Aplicación | Justificación |
|---|---|---|---|
| `logging_collector` | on | Reinicio | El servidor guarda su propia bitácora en archivos |
| `log_connections` | on | Recarga, en sesiones nuevas | Saber quién entra o intenta entrar |
| `log_disconnections` | on | Recarga, en sesiones nuevas | Saber cuándo termina cada sesión y cuánto duró |
| `log_line_prefix` | `%m [%p] user=%u db=%d app=%a client=%h ` | Recarga | Identificar usuario, base, aplicación y origen |
| `log_statement` | `ddl` y después `mod` | Recarga | Registrar privilegios, estructura y cambios de datos |
| `log_rotation_age` | 0 | Recarga | Ajuste propio: mantener un solo archivo durante la práctica |

Se eligió `mod` y no `all` porque registra las modificaciones sin llenar la bitácora con cada consulta ni copiar en ella más datos personales.

## 3. Eventos observados

| Tipo | Evidencia | Interpretación |
|---|---|---|
| Acceso | L20 | A las 23:20:26 UTC alguien usó el nombre `app_ventas` con una contraseña incorrecta desde 127.0.0.1. No prueba que haya sido la aplicación |
| Privilegio | L31 | `postgres` otorgó UPDATE sobre `clientes` a `app_ventas` |
| Estructura | L32 | `postgres` agregó la columna `segmento` |
| Datos | L47 | `app_ventas` cambió el teléfono del cliente 3. No se conoce el valor anterior |
| Error | L53 y L54 | `soporte_ana` intentó borrar al cliente 5 y fue rechazada por falta de permisos |
| Configuración | L41 a L43 | `postgres` cambió `log_statement` a `mod` y el servidor aplicó el cambio |

## 4. Auditoría del dato

La tabla `auditoria.cambios_clientes` guarda una fila por cada registro modificado, con el contexto de la sesión y el registro completo antes y después en formato JSONB. Está en un esquema sin acceso público.

El disparador ejecuta una función con `SECURITY DEFINER`. Así, `app_ventas` genera registros de auditoría sin tener permiso para leerlos ni modificarlos. La función fija su `search_path` para que nadie la engañe con objetos del mismo nombre en otro esquema.

Se guarda `session_user` porque identifica al rol que inició la sesión. Dentro de la función, `current_user` siempre devuelve `postgres`.

**Resultado del incidente auditado:** el 16 de diciembre a las 23:38:00 UTC, `app_ventas` cambió el RFC del cliente 3 de `GAMA780912XYZ` a `GAMA780912ZZZ`, desde 127.0.0.1 y con `app-ventas-web`.

## 5. Limitaciones

- **Lecturas.** `soporte_ana` consultó el RFC y el teléfono de María García. La bitácora muestra que se conectó (L136 a L139), pero no qué leyó.
- **Volumen.** Un UPDATE sin WHERE dejó una línea en la bitácora y cinco filas en la auditoría. Con un millón de clientes serían un millón de filas.
- **Administrador con control total.** `postgres` desactivó el disparador, cambió el RFC y lo reactivó (L133 a L135). La tabla de auditoría no lo registró. La bitácora sí, pero quien controla el servidor también podría alterarla.
- **Eventos anteriores a la configuración.** El primer cambio del RFC no puede reconstruirse.
- **Identidad.** Se identifica al rol, no a la persona. Si varias personas usan `app_ventas`, no se distinguen.

## 6. Riesgos de la bitácora

- **Secretos expuestos.** `CREATE ROLE ... PASSWORD` dejó una contraseña en texto claro. Se sustituyó por `<REDACTED>` al exportar, pero en un sistema real habría que cambiarla.
- **Datos personales.** Las sentencias registradas contienen RFC, teléfono y correo (L47, L110 y L121). Los datos de esta práctica son ficticios.
- **Pérdida.** Si se elimina el contenedor con su volumen, o se depuran los archivos, la evidencia desaparece. Por eso se exportó con su hash SHA-256.
- **Acceso de terceros.** Debe leerla solo el personal autorizado y conservarse una copia fuera del servidor.

## 7. Cronología y conclusión

La cronología completa, con 22 eventos y un hueco declarado, está en `evidencias/15-cronologia.md`.

**¿Con esta configuración puede demostrarse quién cambió un dato sensible y qué valor tenía antes?**

Sí, mientras la bitácora y el disparador estén activos. El cambio de la Actividad 12 se demuestra por completo con dos fuentes que coinciden. Hay tres condiciones: que la configuración exista antes del incidente, que nadie desactive los mecanismos y que una persona distinta al administrador custodie la evidencia. Aun así, se demuestra qué rol hizo el cambio, no qué persona.

## Preguntas de reflexión

**1. ¿Por qué la auditoría no puede configurarse después de un incidente para investigarlo?**

Porque solo registra lo que ocurre desde que se activa. El primer cambio del RFC ya había pasado y ninguna configuración posterior pudo recuperar quién lo hizo.

**2. ¿Por qué conviene que la bitácora la administre el propio servidor y no el mecanismo de despliegue?**

Porque la ubicación y la forma de leerla son iguales en cualquier instalación. Si depende de Docker, por ejemplo, la bitácora que guarda el contenedor se pierde al eliminarlo.

**3. ¿Por qué el prefijo de línea es tan importante como el nivel de `log_statement`?**

Porque el nivel dice qué ocurrió y el prefijo dice quién, cuándo y desde dónde. Una sentencia sin usuario ni dirección no permite atribuir el cambio.

**4. ¿Qué diferencia práctica hay entre registrar la sentencia y registrar el cambio en el dato?**

La sentencia muestra la instrucción, pero no a cuántos registros afectó ni qué valor tenían. El cambio en el dato permite saber qué se modificó en cada registro y restaurarlo.

**5. ¿Qué evidencia ofrece `pg_stat_activity` que no ofrece la bitácora, y viceversa?**

`pg_stat_activity` muestra qué está ejecutando una sesión en este momento, incluso un SELECT, pero desaparece al terminar. La bitácora conserva la historia, aunque con `mod` no incluye las consultas. En la práctica, el reporte de 90 segundos se vio en la primera y su duración quedó en la segunda.

**6. Si el administrador puede cambiar `log_statement` a `none` y desactivar el disparador, ¿quién audita al administrador?**

Debe hacerlo otra área, como auditoría interna o seguridad, con una copia de la bitácora en un sistema externo que el administrador no pueda modificar. Desactivar los controles deja rastro, pero solo sirve si alguien más lo revisa.

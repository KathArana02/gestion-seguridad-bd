# Expediente de auditoría interna — Base comercial

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

Comercializadora Norte S.A. de C.V. Los datos de clientes son ficticios. En este expediente el RFC se muestra solo con sus últimos tres caracteres.

"L" indica la línea de `evidencias/E5-bitacora-postgresql.log`, "M" la de `evidencias/E6-mongodb/bitacora-mongod.log` y "A" el `id_evento` de `auditoria.cambios_clientes`.

## Resumen para auditoría

| Solicitud | Respuesta | Sección |
|---|---|---|
| A1. Qué datos existen y quién es responsable | Siete conjuntos en dos motores, con responsables propuestos y pendientes de aceptación | 4 |
| A2. Qué significa cada columna y cuáles son sensibles | Las 11 columnas están descritas; 7 contienen datos personales | 4 |
| A3. Qué se registra, dónde y cuánto tiempo | Está configurado y demostrado en PostgreSQL y es parcial en MongoDB. La conservación es una propuesta | 2, 3 y 5 |
| A4. Qué reglas rigen | Seis políticas redactadas, pendientes de aprobación | 6 |
| A5. Los cambios estaban autorizados | **No puede afirmarse.** Solo 1 de 20 cambios de estructura o privilegios tiene folio | 7 |
| A6. Qué limitaciones hay y quién las aceptó | Están documentadas. **Nadie las ha aceptado formalmente** | 9 |

## 1. Alcance

| Elemento | Detalle |
|---|---|
| PostgreSQL | 16.16, contenedor Docker `dba-u3-pg` (imagen `postgres:16`), base `comercial` |
| MongoDB | 7.0.50 Community, contenedor Docker `dba-u3-mongo` (imagen `mongo:7`), base `comercial` |
| Periodo en PostgreSQL | 16-dic-2026 22:58:23 a 17-dic-2026 02:48:37 UTC |
| Periodo en MongoDB | 17-dic-2026 02:00:56 a 02:20:29 UTC |
| Hora local | Sinaloa, 7 horas menos que UTC |
| Responsable del expediente | Arana Hernández Katherine, en función de DBA |

El periodo son unas horas de práctica y no las últimas semanas que pide A5. Las evidencias provienen de los LAB-01, LAB-02 y LAB-03.

## 2. Configuración de auditoría (A3)

| Mecanismo | Qué registra | Evidencia |
|---|---|---|
| Bitácora de PostgreSQL | Conexiones, desconexiones, errores y sentencias de estructura, privilegios y modificación, con usuario, aplicación y origen | E1; activación en L11 a L16 y L41 a L43 |
| Disparador `trg_auditoria_clientes` | Registro completo antes y después de cada cambio en `clientes` | E3 (estado `O`, habilitado), E4 y creación en L104 |
| Perfilador de MongoDB | Modificaciones con usuario y aplicación, mientras esté activo | E6, `system-profile.json` y `system-profile-actividad-3.json` |
| Bitácora de mongod | Accesos y cambios del perfilador | E6, `bitacora-mongod.log` (accesos fallidos en M529, M549 y M553) |
| Instantáneas de privilegios de MongoDB | Roles existentes en un momento dado | LAB-02, `evidencias/07-privilegios-control-compensatorio.md` |

**Desde cuándo.** Los privilegios y la estructura se registran desde las 23:16:38 UTC del 16 de diciembre (L16). Las modificaciones, desde las 23:25:13 UTC (L43). Lo anterior no puede reconstruirse.

## 3. Bitácora interpretada (A3 y A5)

### Evento 1 — Cambio del RFC de María García por la aplicación

| Pregunta | Respuesta |
|---|---|
| ¿Quién? | Rol `app_ventas` |
| ¿Cuándo? | 16-dic-2026 23:38:00.263 UTC (16:38:00 en Sinaloa) |
| ¿Desde dónde? | 127.0.0.1, con la aplicación declarada `app-ventas-web` |
| ¿Qué ocurrió? | El RFC del cliente 3 pasó de terminar en `XYZ` a terminar en `ZZZ` |
| Tipo de evento | Modificación de datos, exitosa |
| Fuente | L107 a L111 y A1 (E4). Los valores anterior y posterior se documentaron en el LAB-01, `evidencias/11-incidente-auditado.md` |

**Qué prueba:** que una sesión autenticada como `app_ventas` hizo el cambio y qué valor había antes. Dos fuentes coinciden.

**Qué no prueba:** qué persona usó la cuenta ni si el cambio estaba autorizado. El nombre de la aplicación lo declara el cliente, así que es un indicio. El RFC ya había cambiado antes de que existiera la bitácora; de esos cambios no hay evidencia.

### Evento 2 — El administrador desactiva la auditoría y cambia el mismo RFC

| Pregunta | Respuesta |
|---|---|
| ¿Quién? | Rol `postgres`, sesión con PID 116 |
| ¿Cuándo? | 16-dic-2026, de 23:41:38.272 a 23:41:38.313 UTC |
| ¿Desde dónde? | Conexión local al servidor, con `psql` |
| ¿Qué ocurrió? | Desactivó el disparador, cambió el RFC del cliente 3 a uno terminado en `GHI` y reactivó el disparador |
| Tipo de evento | Estructura y modificación de datos, exitosas |
| Fuente | L133, L134 y L135. No existe una fila correspondiente en E4 |

**Qué prueba:** que el administrador puede evitar la auditoría del dato, y que la bitácora lo detectó.

**Qué no prueba:** quién usó la cuenta `postgres`, que es compartida, ni el motivo. El valor anterior no quedó registrado; se deduce que terminaba en `ZZZ`.

### Evento 3 — La aplicación intenta borrar y desactivar la auditoría

| Pregunta | Respuesta |
|---|---|
| ¿Quién? | Rol `app_ventas`, PID 215 |
| ¿Cuándo? | 16-dic-2026 23:41:21.287 a 23:41:21.289 UTC |
| ¿Desde dónde? | 127.0.0.1, aplicación declarada `app-ventas-web` |
| ¿Qué ocurrió? | Intentó borrar `auditoria.cambios_clientes` y desactivar el disparador |
| Tipo de evento | Error por falta de permisos; ambas acciones fueron **rechazadas** |
| Fuente | L126 a L131 |

**Qué prueba:** que los permisos impidieron a la aplicación alterar la auditoría y que el intento quedó registrado.

**Qué no prueba:** si fue una persona o una falla del programa. Una aplicación de ventas no tiene razón para ejecutar esas sentencias, por lo que debe investigarse.

### Evento 4 — Cambio autorizado de estructura

| Pregunta | Respuesta |
|---|---|
| ¿Quién? | Rol `postgres`, PID 496 |
| ¿Cuándo? | 17-dic-2026 02:47:11.112 UTC (16-dic 19:47:11 en Sinaloa) |
| ¿Desde dónde? | Conexión local al servidor, con `psql` |
| ¿Qué ocurrió? | Agregó la columna `canal_alta` a `clientes` |
| Tipo de evento | Estructura, exitosa |
| Fuente | L179 y folio CAM-2026-014 |

**Qué prueba:** que el cambio coincide con una solicitud aprobada y se hizo dentro de su ventana.

**Qué no prueba:** una aprobación independiente, porque la misma cuenta registró la solicitud y ejecutó el cambio.

## 4. Elementos de gobierno (A1 y A2)

- **Responsables.** Cada conjunto tiene propietario, custodio y usuarios en `evidencias/02-responsables.md`. El DBA es custodio y no propietario. Es una propuesta que las áreas deben aceptar.
- **Catálogo.** `evidencias/04-catalogo.md` contiene siete conjuntos: cuatro en PostgreSQL y tres en MongoDB.
- **Diccionario.** Las 11 columnas de `clientes` tienen comentario en el motor (L153 a L163 y L180) y se exportaron en `evidencias/diccionario-clientes.csv`. La clasificación, la finalidad y las reglas están en `evidencias/03-diccionario.md`.

**Columnas con datos personales:** nombre, correo, teléfono, RFC y edad; de forma indirecta, ciudad y código postal.

## 5. Conservación (A3)

Los criterios completos están en `evidencias/05-conservacion.md`.

| Registro | Periodo propuesto |
|---|---|
| Accesos y modificaciones de PostgreSQL | 12 meses |
| Privilegios y estructura de PostgreSQL | 24 meses, en un extracto sin secretos |
| `auditoria.cambios_clientes` | 12 meses; plazo a confirmar con el área jurídica |
| Bitácora de mongod | 12 meses |
| Exportación de `system.profile` | 12 meses |
| Instantáneas de privilegios de MongoDB | 24 meses |

**Situación actual:** solo existen exportaciones manuales con hash. Falta aprobar los plazos, automatizar la copia y guardarla fuera del servidor.

## 6. Políticas (A4)

| Política | Regla principal | Evidencia disponible hoy | Qué falta |
|---|---|---|---|
| [POL-01 Acceso](politicas/POL-01-acceso.md) | Acceso con solicitud aprobada por el propietario y revisión trimestral | E2, L30 y L31 | Solicitudes con folio y actas |
| [POL-02 Respaldo](politicas/POL-02-respaldo.md) | Respaldo diario, 30 días y prueba trimestral | Ninguna | Todo; se diseña en la Unidad V |
| [POL-03 Retención](politicas/POL-03-retencion.md) | 12 o 24 meses según el registro | E5 y E6 con hash | Plazo jurídico, automatización y actas |
| [POL-04 Restauración](politicas/POL-04-restauracion.md) | Autorización previa y verificación de controles | E1 y E3 como referencia | Una restauración probada |
| [POL-05 Datos sensibles](politicas/POL-05-datos-sensibles.md) | Finalidad aprobada y toda modificación auditada | E3, E4 y L110 | Registro de lecturas y vista enmascarada |
| [POL-06 Cambios](politicas/POL-06-cambios-produccion.md) | Folio, ventana y conciliación mensual | CAM-2026-014 y L179 | Pruebas previas y aprobación independiente |

Las políticas se redactaron **después** de los eventos de los LAB-01 y LAB-02. Por eso los cambios anteriores no se presentan como incumplimientos de una política vigente, sino como cambios sin evidencia de autorización.

## 7. Conciliación de cambios (A5)

| Resultado | Cantidad | Líneas |
|---|---|---|
| Con folio y dentro de la ventana | 1 | L179 |
| Sin folio, de preparación del laboratorio | 16 | L30 a L34, L41, L56, L66 a L68, L80, L103, L104 y L164 a L166 |
| Sin folio, con hallazgo propio | 3 | L129, L133 y L135 |
| **Total** | **20** | |

Además, quedaron fuera de la consulta tres modificaciones de datos sin folio: los cambios de RFC de L110 y L134, y el cambio masivo de L140. El detalle está en `evidencias/06-conciliacion.md`.

**Respuesta a A5:** con la evidencia disponible no puede demostrarse que los cambios estuvieran autorizados. Solo CAM-2026-014 lo está, y con una aprobación simulada.

## 8. Hallazgos

Ningún hallazgo se corrigió antes de registrarlo.

| ID | Hallazgo | Fuente | Severidad | Impacto | Recomendación | Decisión requerida de |
|---|---|---|---|---|---|---|
| H-01 | El administrador desactivó la auditoría y cambió un RFC sin autorización registrada | L133 a L135; ausencia en E4 | **Alta** | Un dato sensible puede cambiarse sin dejar valor anterior ni responsable en la auditoría | Cuentas de administrador individuales, copia de la bitácora fuera de su control y aviso inmediato ante `DISABLE TRIGGER` | Dirección y Auditoría interna |
| H-02 | `app_ventas` cambió el RFC de María García sin solicitud registrada y después intentó alterar la auditoría | L110 y A1; L126 a L131 | **Alta** | Facturación con un RFC incorrecto; posible uso indebido de la cuenta | Confirmar el RFC con la clienta, investigar el origen y cambiar la contraseña de la cuenta | Gerencia Comercial y Auditoría interna |
| H-03 | Una contraseña quedó en texto claro en la bitácora del servidor | L33 (sustituida en E5) | **Alta** | Quien lea la bitácora obtiene una credencial | Asignar contraseñas con un método que no las escriba en la sentencia, limitar la lectura y cambiar toda contraseña expuesta. El rol afectado ya se eliminó (L34) | Responsable de TI |
| H-04 | MongoDB Community no registra quién cambia privilegios; durante el LAB-02 se otorgó `dbAdmin` a `app_ventas` sin evidencia del autor (se retiró al terminar) | LAB-02, Actividad 7; M1 a M648 sin `grantRoles` | **Alta** | No puede atribuirse un abuso de permisos | Evaluar Enterprise o Atlas; mientras tanto, instantáneas automáticas y aceptación formal del riesgo | Dirección |
| H-05 | 16 cambios de estructura o privilegios y un cambio masivo de datos no tienen folio | Sección 7; L140 | **Media** | No se demuestra que estuvieran autorizados | Registrar de forma retroactiva la preparación del entorno, señalándola como tal, y exigir folio desde la aprobación de POL-06 | Comité de cambios |
| H-06 | El RFC del cliente 3 difiere entre motores: la última modificación registrada termina en `GHI` en PostgreSQL y en `XYZ` en MongoDB | L134; E6, `system-profile-actividad-3.json` | **Media** | La empresa no sabe cuál es el valor correcto | Definir una fuente oficial y conciliar ambos motores | Gerencia Comercial |
| H-07 | `soporte_ana` puede leer la tabla completa, incluido el RFC, y sus consultas no se registran | E2; L136 a L139 | **Media** | Exposición de datos personales que no podría detectarse | Crear una vista enmascarada para soporte y evaluar el registro de lecturas con pgaudit | Gerencia Comercial |
| H-08 | El perfilador de MongoDB queda apagado después de reiniciar, sin aviso | LAB-02, Actividad 8; quedó en nivel 0 | **Media** | Las modificaciones posteriores no dejan rastro | Configurarlo de forma permanente y revisar su estado después de cada reinicio | Responsable de TI |
| H-09 | No existe evidencia de respaldos ni de pruebas de restauración | POL-02 y POL-04 | **Alta** | Una falla podría causar pérdida definitiva de datos y evidencia | Diseñar e implementar el mecanismo en la Unidad V | Dirección y responsable de TI |
| H-10 | La bitácora original está solo en el servidor que la produce y sin rotación | L12; `evidencias/05-conservacion.md` | **Media** | Puede perderse, alterarse o llenar el disco | Rotación diaria y copia automática a un servidor separado | Responsable de TI |
| H-11 | Cliente posiblemente duplicado | Registros 1 y 7; `evidencias/01-calidad.md` (C1) | **Media** | Comunicaciones repetidas e historial dividido | Confirmar con el cliente antes de fusionar | Gerencia Comercial |
| H-12 | RFC incompleto y RFC ausente | Registros 7 y 8 (C2) | **Media** | No se puede facturar correctamente | Solicitar el dato al cliente y validar el formato al capturar | Gerencia Comercial |
| H-13 | Correo, edad, teléfono y código postal no válidos | Registros 7 y 8 (C3 a C5) | **Baja** | Notificaciones fallidas y analítica con errores | Corregir con autorización y agregar restricciones | Gerencia Comercial |

## 9. Limitaciones conocidas y riesgos aceptados (A6)

Ningún riesgo está aceptado todavía. La tabla indica quién debería hacerlo por escrito.

### Verificado en los laboratorios

| Limitación | Evidencia | Quién debería aceptar el riesgo |
|---|---|---|
| El administrador puede desactivar la auditoría | L133 a L135 | Dirección |
| Las lecturas no se registran en PostgreSQL con `mod` | L136 a L139 | Gerencia Comercial |
| MongoDB Community no atribuye los cambios de privilegios | LAB-02, Actividad 7 | Dirección |
| El perfilador se apaga al reiniciar y `getLog` pierde eventos | LAB-02, Actividad 8 | Responsable de TI |
| No hay evidencia anterior a la configuración; el primer cambio del RFC y la creación de `dba.bitacora` no aparecen | L11 a L16; LAB-01, Actividad 3 | Auditoría interna |
| Se identifica al rol, no a la persona | Cuentas compartidas `postgres` y `app_ventas` | Dirección |
| La misma cuenta administra los datos, la auditoría y el registro de cambios | `evidencias/04-catalogo.md`, propietario técnico `postgres`; L177 y L179 | Auditoría interna |
| El hash detecta cambios posteriores a la exportación, no anteriores, y hoy se guarda junto al archivo | `evidencias/E5-bitacora-postgresql.sha256` | Auditoría interna |

### Documentado, pero no practicado en los laboratorios

| Tema | Situación |
|---|---|
| Auditoría nativa de MongoDB Enterprise y Atlas | Según la documentación registra los cambios de privilegios. No se comprobó |
| Extensión pgaudit para registrar lecturas | Parte opcional del LAB-01; no se realizó |
| Apagado del registro en una sola sesión | Un superusuario puede usar `SET log_statement` y la bitácora con nivel `mod` no lo muestra |
| Envío de la bitácora a un servidor externo | Se recomienda; no está implementado |
| Respaldo y restauración | Corresponden a la Unidad V |

## 10. Índice de evidencias

| Archivo | Contenido | SHA-256 |
|---|---|---|
| `evidencias/diccionario-clientes.csv` | Diccionario exportado | `1ce8c8dfba77fcd1d7a17753d0aee204e2e4e2102277254a4314d3bec95b5c39` |
| `evidencias/E1-configuracion-registro.txt` | Configuración de registro | `ac6bcd3b5fa2556215ee890eb3931e209ef0ca7e59325911f6fd7dcd208d18ed` |
| `evidencias/E2-privilegios.txt` | Privilegios vigentes | `62cf01a945a8ee22d8d504f2ca7ceeaf22d739c62f6a00a2dc70da495372dbbc` |
| `evidencias/E3-disparadores.txt` | Disparador habilitado | `3f1b4fdf71681c2f0b57eef2393bee3097ee15b8f078b769134fb5c88cf3e5bf` |
| `evidencias/E4-muestra-auditoria.txt` | Muestra de la auditoría | `5f35e6c3388797de443a068085c724590c2d3a287fe05915f8ea2c2703428715` |
| `evidencias/E5-bitacora-postgresql.log` | Bitácora de PostgreSQL | `6f4b6d60413cfdb149a965928d662c38a6026f747e5415e8f119bfa3a59f7735` |
| `evidencias/E6-mongodb/system-profile.json` | Estado final del perfilador | `e47c28281b2051feda9f9d402149bbed7bae1d8e270ca820cb2c13f588144d48` |
| `evidencias/E6-mongodb/system-profile-actividad-3.json` | Operaciones perfiladas | `360160b33de7a1565ff6ab8cafe86e70069ac63ba0b58bbab7ab539a585b58b2` |
| `evidencias/E6-mongodb/bitacora-mongod.log` | Bitácora de mongod | `ab6832eba9807d1141d5205e6dd466d62e8163ccfedc5a6b4ae1662a12c6cc6e` |

| Documento | Contenido |
|---|---|
| `evidencias/01-calidad.md` a `06-conciliacion.md` | Actividades 1 a 5 y 7 |
| `evidencias/07-evidencias-tecnicas.md` | Actividad 8 |
| `evidencias/E6-mongodb/09-comparacion.md` | Comparación de motores, copiada del LAB-02 |
| `politicas/POL-01` a `POL-06` | Actividad 6 |
| `sql/01` a `04` | Sentencias ejecutadas |
| `capturas/01` a `07` | Capturas de apoyo |

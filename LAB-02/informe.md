# Informe — LAB-02: Trazabilidad en MongoDB Community

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Materia:** Gestión de Seguridad y Desempeño de Bases de Datos
- **Unidad:** III — Auditoría, trazabilidad y gobierno práctico de datos
- **Fecha de ejecución:** 16 de diciembre de 2026

Las horas están en UTC. Las de la práctica corresponden al 17 de diciembre en UTC y a la noche del 16 en Sinaloa (7 horas menos). "L" indica la línea de `evidencias/bitacora-mongod.log`.

## 1. Despliegue, edición y limitación

Se usó MongoDB 7.0.50 en un contenedor Docker (`dba-u3-mongo`, imagen `mongo:7`) con autorización habilitada mediante `--auth`.

Es la edición **Community**: `buildInfo.modules` devolvió una lista vacía. **Esta edición no tiene auditoría nativa**, que solo existe en MongoDB Enterprise y en Atlas M10 o superior. Este laboratorio documenta la trazabilidad que sí ofrece Community y lo que no puede demostrarse con ella.

## 2. Perfilador

Con el perfilador apagado, el primer cambio del RFC no dejó rastro. En nivel 2 quedaron registradas la consulta, la modificación y la eliminación hechas por `app_ventas`, con usuario, cliente, aplicación y hora.

Después se aplicó un filtro para registrar solo `insert`, `update` y `remove`. Se redujo el volumen, pero se dejaron de registrar las lecturas.

**Costo y límites.** El perfilador está diseñado para analizar el desempeño. Puede afectar el rendimiento, guarda en una colección de 1 MB que se sobrescribe y no conserva el valor anterior de los datos.

## 3. Bitácora de mongod

Se escribe en la salida estándar del proceso, porque no se configuró `systemLog`. Se consultó con `getLog`.

- **Accesos:** mostró el intento de `app_ventas` con contraseña incorrecta (código 18, L529) y el de `usuario_inexistente` (código 11, L549 y L553), además de los accesos correctos.
- **Configuración:** registró cada cambio del perfilador, pero sin el usuario. Se atribuyó a `admin` relacionando la conexión `conn12` de los cambios (L351, L447 y L461) con su autenticación (L281).

## 4. Privilegios

Se otorgó el rol `dbAdmin` a `app_ventas`. Ni el perfilador en nivel 2 ni la bitácora lo registraron.

Como **control compensatorio** se tomaron instantáneas de privilegios. Permitieron detectar el rol nuevo y el intervalo en que apareció, pero no quién lo otorgó ni la hora exacta. Un permiso otorgado y retirado entre dos instantáneas pasaría inadvertido. **No equivalen a la auditoría nativa.**

## 5. Conservación

Se exportaron el perfilador y la bitácora con su hash SHA-256 antes de reiniciar. Después del reinicio:

- El perfilador volvió a nivel 0 y perdió el filtro.
- Las 2 operaciones ya registradas se conservaron.
- `getLog` pasó de 289 eventos a 80.

El riesgo principal es que, tras un reinicio, el registro de operaciones queda apagado sin ningún aviso.

## 6. Comparación

| Necesidad | PostgreSQL (LAB-01) | MongoDB Community |
|---|---|---|
| Accesos | Sí | Sí |
| Cambio de privilegios con autor | Sí | No |
| Modificación de datos con autor | Sí | Parcial, con el perfilador activo |
| Valor anterior | Sí, con el disparador | No |
| Lecturas | No, con `mod` | Parcial, con nivel 2 |

La tabla completa, con Enterprise/Atlas, está en `evidencias/09-comparacion.md`.

## 7. Recomendación

Para una organización que **necesite** demostrar quién cambia los privilegios en MongoDB, recomiendo evaluar MongoDB Enterprise o Atlas (M10 o superior), porque con Community no es posible atribuir esos cambios.

Mientras se decide, recomiendo:

1. Instantáneas de privilegios automáticas, con copia en otro servidor.
2. Cuentas de administrador individuales, no compartidas.
3. Autorización previa y registrada de cada cambio de permisos.
4. `systemLog` hacia un archivo y `operationProfiling` en la configuración permanente, evaluando antes su costo.
5. Registrar la limitación como un riesgo aceptado formalmente por Dirección.

| Hechos verificados en la práctica | Supuestos o información documental |
|---|---|
| Community no registró `grantRolesToUser` en ninguna de las dos fuentes | Enterprise y Atlas registrarían el cambio con su autor, según la documentación |
| Las instantáneas detectan el cambio, pero no al autor | El costo de la licencia se justifica para la organización |
| El reinicio apagó el perfilador | El perfilador permanente tendría un impacto aceptable en producción |

## Preguntas de reflexión

**1. ¿Por qué el perfilador no debe presentarse como un mecanismo de auditoría de seguridad?**

Porque fue creado para analizar el desempeño. No registra los cambios de privilegios, se apaga al reiniciar, sobrescribe su contenido y cualquier administrador de la base puede apagarlo o borrarlo.

**2. ¿Por qué el perfilador sí aporta trazabilidad aunque no sea auditoría?**

Porque mientras está activo relaciona cada operación con un usuario, un cliente, una aplicación y una hora. Gracias a eso se pudo atribuir el segundo cambio del RFC.

**3. ¿Qué riesgo introduce el nivel 2 al registrar filtros de consultas que pueden contener datos personales?**

Crea otra copia de esos datos. Si alguien busca por RFC o teléfono, ese valor queda en `system.profile`, donde podría leerlo personal que no necesita conocerlo. En la práctica ya aparecieron un RFC y un teléfono, y este último también llegó a la bitácora (L495).

**4. ¿Qué diferencia hay entre detectar un cambio y atribuirlo a alguien?**

Detectar es saber que algo es distinto; atribuir es demostrar quién lo hizo. Las instantáneas detectaron el rol `dbAdmin`, pero no permiten señalar a un responsable.

**5. ¿Por qué reconocer una limitación técnica es parte del trabajo profesional del DBA?**

Porque Dirección decide con la información que recibe. Si el DBA afirma que existe una auditoría que no existe, la organización descubrirá el hueco durante un incidente, cuando ya no puede corregirse. Documentarlo a tiempo permite aceptar el riesgo o resolverlo.

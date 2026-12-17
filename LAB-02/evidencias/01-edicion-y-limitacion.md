# Actividad 1 — Lo que no existe en esta edición

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos y resultado

```js
db.version()                                  // 7.0.50
db.adminCommand({ buildInfo: 1 }).modules     // []
db.serverCmdLineOpts().parsed
// { net: { bindIp: '*' }, security: { authorization: 'enabled' } }
```

La línea 35 de `bitacora-mongod.log` también registra `"modules":[]` al arrancar, y la 39 las opciones usadas.

Capturas: `capturas/01-contenedor.png`, `02-usuarios.png` y `03-edicion-community.png`.

## Interpretación

Es **MongoDB 7.0.50 Community Edition** con control de acceso habilitado. Esta edición **no tiene auditoría nativa**. Lo que se usa en este laboratorio, el perfilador y la bitácora de `mongod`, aporta trazabilidad parcial y no la sustituye.

## Preguntas

**1. ¿Qué edición de MongoDB estás usando? ¿Qué evidencia lo demuestra?**

Community. La evidencia es que `modules` está vacío; en Enterprise incluiría `"enterprise"`.

**2. ¿A dónde escribe tu servidor su bitácora? ¿Cómo lo sabes?**

A la salida estándar del proceso. En las opciones de arranque no aparece la sección `systemLog`, así que no hay un archivo configurado. Al ser un contenedor, Docker recibe esa salida y puede consultarse con `docker logs dba-u3-mongo`. Los eventos recientes también se leen desde `mongosh` con `getLog`.

**3. Según REF-U3-04, ¿qué cuatro categorías de eventos registraría la auditoría nativa?**

1. Cambios de esquema (DDL).
2. Eventos de conjuntos de réplicas y clústeres fragmentados.
3. Autenticación y autorización.
4. Operaciones CRUD, que requieren `auditAuthorizationSuccess: true`.

**4. ¿Qué tendría que evaluar una organización antes de licenciar Enterprise o migrar a Atlas solo para obtener auditoría?**

- Si una norma, un contrato o un riesgo concreto exige atribuir cambios de privilegios.
- El costo de la licencia, o de un clúster Atlas M10 o superior, frente a ese riesgo.
- El esfuerzo de migración y si los datos pueden salir a la nube.
- El volumen de registros, su almacenamiento y quién los revisará.
- Si un control compensatorio documentado es suficiente mientras tanto.

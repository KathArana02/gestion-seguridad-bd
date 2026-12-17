# Actividad 2 — Propietarios, custodios y usuarios

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Origen de la matriz.** La guía pide partir de la matriz de la Unidad II (LAB-03, Actividad 11). No estuvo disponible al elaborar este documento, por lo que la matriz se construyó con el escenario, los comentarios de la base y los privilegios vigentes (`E2-privilegios.txt`). Debe compararse con la de la Unidad II antes de aprobarse.

**Estado:** propuesta. Las áreas nombradas deben aceptar formalmente su responsabilidad.

## Matriz

| Conjunto de datos | Propietario | Custodio | Usuarios autorizados | Quién aprueba accesos | Quién aprueba correcciones |
|---|---|---|---|---|---|
| `comercial.public.clientes` (PostgreSQL) | Gerencia Comercial | DBA | `app_ventas` (consultar y modificar) y `soporte_ana` (consultar) | Gerencia Comercial | Gerencia Comercial; si es el RFC, con facturación |
| `auditoria.cambios_clientes` (PostgreSQL) | Auditoría interna | DBA | Auditoría interna, solo lectura. Hoy no existe un rol para ella | Auditoría interna | Nadie: no se corrige. La depuración la autorizan Auditoría interna y el área jurídica |
| Bitácora de PostgreSQL y vista `dba.bitacora` | Auditoría interna | DBA | DBA y Auditoría interna, solo lectura | Auditoría interna | Nadie: no se corrige |
| `comercial.clientes` (MongoDB) | Gerencia Comercial | DBA | `app_ventas` (readWrite) | Gerencia Comercial | Gerencia Comercial; si es el RFC, con facturación |
| `comercial.system.profile` (MongoDB) | Auditoría interna | DBA | DBA y Auditoría interna, solo lectura | Auditoría interna | Nadie: no se corrige |
| `gobierno.solicitudes_cambio` (PostgreSQL) | Comité de cambios | DBA | Comité de cambios y Auditoría interna | Comité de cambios | Comité de cambios, con una solicitud nueva |

## Interpretación

- El DBA es custodio de todos los conjuntos y propietario de ninguno.
- En el motor, `postgres` es el propietario técnico de todas las tablas (`04-catalogo.md`). Eso significa que puede hacer todo, no que deba decidir.
- La matriz describe lo que **debería** ocurrir. Hoy el custodio también podría alterar la auditoría, la bitácora y el registro de cambios. Está registrado como limitación en `EXPEDIENTE.md`.

## Preguntas

**1. ¿Por qué el propietario de `auditoria.cambios_clientes` no debería ser el mismo que opera `clientes`?**

Porque la auditoría vigila a quien opera. Si la misma área modifica los datos y decide qué se conserva en la auditoría, puede autorizar el borrado de la evidencia de sus propios errores. En el LAB-01 se comprobó: `postgres` desactivó el disparador y cambió un RFC sin dejar registro en la tabla (`E5-bitacora-postgresql.log`, L133 a L135).

**2. ¿Quién debería poder leer las bitácoras y la vista `dba.bitacora`?**

Solo el DBA, para operar, y Auditoría interna, para revisar. La línea 33 de la bitácora original guardó una contraseña en texto claro y otras líneas contienen RFC, teléfonos y correos. Dar acceso a la bitácora equivale a dar acceso a esos datos, aunque la persona no tenga permiso sobre `clientes`.

**3. ¿Qué ocurre con la responsabilidad sobre un dato cuando nadie la tiene asignada?**

Nadie decide y todos suponen que lo hace otro. En el problema inicial, el RFC de María García cambió y nadie podía decir quién lo hizo ni si estaba permitido. La bitácora resolvió la primera parte; la segunda requiere un propietario que pueda responder si autorizó el cambio.

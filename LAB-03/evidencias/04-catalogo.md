# Actividad 4 — Catálogo mínimo de datos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Información técnica obtenida

| Esquema | Tabla | Propietario técnico | Filas estimadas | Tamaño | Descripción en el motor |
|---|---|---|---|---|---|
| auditoria | cambios_clientes | postgres | 10 | 32 kB | No tiene |
| public | clientes | postgres | 7 | 24 kB | Sí |

Consulta: `sql/03-inventario-tablas.sql`. Captura: `capturas/04-inventario.png`. La tabla `gobierno.solicitudes_cambio` se creó después, en la Actividad 7, y por eso no aparece.

`postgres` es el propietario técnico: el rol que creó los objetos. El propietario del dato se indica en el catálogo.

## Catálogo

Servidores: `dba-u3-pg` (PostgreSQL 16.16) y `dba-u3-mongo` (MongoDB 7.0.50 Community), ambos en contenedores Docker.

| ID | Conjunto de datos | Motor | Ubicación | Propietario | Custodio | Clasificación | ¿Datos personales? | Finalidad | Conservación | Diccionario |
|---|---|---|---|---|---|---|---|---|---|---|
| CAT-01 | Clientes | PostgreSQL 16 | `dba-u3-pg / comercial / public.clientes` | Gerencia Comercial | DBA | Confidencial | Sí | Ventas, facturación y atención | Mientras exista la relación comercial; después, plazo a confirmar con el área jurídica | `diccionario-clientes.csv` |
| CAT-02 | Auditoría de clientes | PostgreSQL 16 | `dba-u3-pg / comercial / auditoria.cambios_clientes` | Auditoría interna | DBA | Confidencial | Sí | Demostrar cambios y conservar el valor anterior | 12 meses; plazo a confirmar con el área jurídica | Pendiente |
| CAT-03 | Registro de cambios | PostgreSQL 16 | `dba-u3-pg / comercial / gobierno.solicitudes_cambio` | Comité de cambios | DBA | Interno | No hoy: solo nombra áreas | Demostrar que un cambio estaba autorizado | 24 meses | Comentario en la tabla; columnas pendientes |
| CAT-04 | Clientes (tienda) | MongoDB 7 | `dba-u3-mongo / comercial / clientes` | Gerencia Comercial | DBA | Confidencial | Sí | Operación de la tienda | Igual que CAT-01 | Pendiente |
| CAT-05 | Perfilado | MongoDB 7 | `dba-u3-mongo / comercial / system.profile` | Auditoría interna | DBA | Confidencial | Sí | Trazabilidad parcial de operaciones | Colección de 1 MB que se sobrescribe; la exportación, 12 meses | Pendiente |
| CAT-06 | Bitácora de PostgreSQL | PostgreSQL 16 | Archivo `log/postgresql-2026-12-16_225823.log`, consultable en `dba-u3-pg / comercial / dba.bitacora` | Auditoría interna | DBA | Confidencial | Sí | Registrar accesos, privilegios y cambios | 12 meses | No aplica |
| CAT-07 | Instantáneas de privilegios | MongoDB 7 | `dba-u3-mongo / auditoria / instantaneas_privilegios` | Auditoría interna | DBA | Interno | No: contiene cuentas y roles | Detectar cambios de permisos | 24 meses | Pendiente |

CAT-06 y CAT-07 no están en la lista de la guía. Se agregaron porque la consulta solo muestra tablas de PostgreSQL y ambos son activos que se usan como evidencia. El criterio de conservación se explica en `05-conservacion.md`.

## Preguntas

**1. ¿Por qué CAT-02 y CAT-05 contienen datos personales aunque su propósito sea la auditoría?**

Porque para demostrar un cambio guardan parte del dato. CAT-02 conserva el registro completo del cliente antes y después. CAT-05 guarda los filtros y los valores nuevos: en el LAB-02 quedaron ahí un RFC y un teléfono. Ambos necesitan la misma protección que la tabla original.

**2. ¿Qué pasa si CAT-01 y CAT-04 tienen propietarios distintos y el RFC de un cliente difiere entre ambos motores?**

No hay forma de saber cuál es el correcto, porque cada propietario puede defender el suyo. Hay que designar una fuente oficial y un responsable del conflicto. **Ya ocurre en este entorno:** la última modificación registrada del RFC del cliente 3 termina en `GHI` en PostgreSQL (E5, L134) y en `XYZ` en MongoDB (`E6-mongodb/system-profile-actividad-3.json`). Se registró como hallazgo H-06.

**3. ¿Qué información del catálogo cambia con más frecuencia y quién debe actualizarla?**

La ubicación, los conjuntos nuevos y los usuarios autorizados. El DBA actualiza los datos técnicos en cada cambio aprobado, y el propietario revisa la clasificación, la finalidad y la conservación. Lo más seguro es que ningún cambio se cierre sin actualizar el catálogo.

# Actividad 5 — Criterio de conservación de bitácoras

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

Los periodos son una **propuesta** basada en lo observado en los laboratorios y no plazos legales. Deben aprobarlos Auditoría interna y el área jurídica.

## Criterio

| Registro | Ubicación actual | Riesgo de pérdida observado | Sensibilidad | Periodo propuesto | Justificación | Dónde se conserva | Quién puede leerlo | Acción al vencer |
|---|---|---|---|---|---|---|---|---|
| Accesos de PostgreSQL | Archivo del colector | Rotación, recreación del servidor o borrado del volumen | Media: usuarios y direcciones | 12 meses | Cubre una revisión anual | Copia diaria en un servidor separado; 3 meses en línea y el resto archivado | DBA y Auditoría interna | Eliminar el archivo y su copia, con acta |
| Cambios de privilegios y estructura | Archivo del colector | El mismo | Alta: puede contener contraseñas | 24 meses, en un extracto mensual sin secretos | Son pocos, y un permiso indebido puede descubrirse mucho después | Extracto mensual con hash, en custodia de Auditoría interna | Auditoría interna y DBA | Eliminar el extracto, con acta |
| Modificaciones de datos (`mod`) | Archivo del colector | El mismo | Alta: contiene datos personales en las sentencias | 12 meses | Comparte archivo con los accesos y permite compararlo con la auditoría | Igual que los accesos | DBA y Auditoría interna | Eliminar el archivo y su copia, con acta |
| `auditoria.cambios_clientes` | Tabla en `comercial` | El administrador puede borrarla o desactivar el disparador | Alta: registro completo del cliente | 12 meses. **Plazo a confirmar con el área jurídica** | El mismo periodo que la bitácora, para poder comparar ambas fuentes | En la tabla y en una exportación mensual con hash | Auditoría interna | Depurar con autorización de Auditoría interna y del área jurídica, con acta |
| Bitácora de mongod | Salida estándar del contenedor; `getLog` solo en memoria | `getLog` bajó de 289 eventos a 80 al reiniciar; la salida se pierde al eliminar el contenedor | Media: accesos y, en algunos casos, valores | 12 meses | Igual que en PostgreSQL, para comparar ambos motores | Archivo configurado con `systemLog` y copia diaria externa. Hoy solo existe la exportación manual | DBA y Auditoría interna | Eliminar el archivo y su copia, con acta |
| `system.profile` | Colección limitada de 1 MB | Se sobrescribe sola; al reiniciar, el perfilador quedó apagado | Alta: filtros y valores con datos personales | 12 meses para la exportación, solo con modificaciones | Es la única fuente que relaciona una modificación con su usuario en MongoDB | Exportación diaria con hash, en un servidor separado | DBA y Auditoría interna | Eliminar la exportación, con acta |
| Instantáneas de privilegios (MongoDB) | `auditoria.instantaneas_privilegios` | Un administrador puede modificarlas | Media: cuentas y roles | 24 meses | El mismo criterio que los privilegios de PostgreSQL | En la colección y en una copia con hash de Auditoría interna | Auditoría interna y DBA | Eliminar, con acta |

## Reglas comunes

1. **Un solo archivo, dos plazos.** PostgreSQL mezcla accesos, privilegios y modificaciones. Guardar todo 24 meses conservaría datos personales más tiempo del necesario. Por eso el archivo completo dura 12 meses y solo se extraen los privilegios para 24.
2. **Investigación abierta.** Si hay un incidente en revisión, se suspende la eliminación de los registros relacionados hasta su cierre, aunque venza el plazo.
3. **Obligaciones por revisar.** El área jurídica debe confirmar los plazos aplicables a la documentación fiscal, por el RFC y la facturación, y a la protección de datos personales.
4. **Conflicto entre auditoría y eliminación.** En el LAB-01 (Actividad 13) se observó que, al borrar un cliente, su registro completo permanece en la auditoría. Si procede eliminar sus datos personales, se propone sustituir esos valores en la auditoría y conservar los metadatos: quién, cuándo, qué operación y qué identificador. La decisión corresponde a Auditoría interna y al área jurídica.

**Estado actual.** Nada de esto está automatizado. Solo existen las exportaciones manuales con hash de los LAB-01, LAB-02 y LAB-03. La rotación está desactivada (E5, L12), así que el archivo crecerá sin límite.

## Preguntas

**1. ¿Por qué la bitácora de cambios de privilegios merece más tiempo de conservación que la de consultas rutinarias?**

Porque un permiso otorgado hoy puede usarse meses después. Al investigar un incidente hay que saber desde cuándo existía el permiso y quién lo dio. Además son pocas líneas, mientras que las consultas ocupan mucho espacio y acumulan datos personales.

**2. ¿Qué control de integridad aplicarás a las bitácoras exportadas?**

Un hash SHA-256 calculado al exportar, como el de `E5-bitacora-postgresql.sha256`. El hash debe guardarlo Auditoría interna en un lugar distinto al archivo, porque quien pueda cambiar ambos puede ocultar la alteración.

**3. ¿Qué diferencia hay entre conservar una bitácora y respaldar una base de datos?**

La bitácora se conserva para demostrar qué ocurrió: no debe cambiar y se elimina al vencer su plazo. El respaldo sirve para recuperar el servicio: se renueva constantemente e interesa el más reciente que funcione. Restaurar un respaldo no explica quién cambió un dato, y una bitácora no permite recuperar la base.

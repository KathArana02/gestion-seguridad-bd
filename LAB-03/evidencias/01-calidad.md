# Actividad 1 — Calidad de datos desde la operación

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

Se insertaron dos registros con errores a propósito (id 7 y 8) y se ejecutaron las verificaciones de `sql/01-verificaciones-calidad.sql`.

## Resultado obtenido

| Verificación | Resultado |
|---|---|
| Duplicados por correo, sin distinguir mayúsculas | 1 correo con 2 registros: 1 y 7 |
| RFC ausente o con formato no válido | 2 registros: 7 (incompleto, 12 caracteres con patrón de persona física) y 8 (ausente) |
| Correo con formato no válido | 1 registro: 8 |
| Edad fuera de rango | 1 registro: 8, con valor -3 |
| Completitud | 7 registros, 0 sin teléfono y 1 sin RFC |

Captura: `capturas/02-calidad.png`. La inserción está en las líneas 148 a 150 de `E5-bitacora-postgresql.log` y en los eventos 9 y 10 de `E4-muestra-auditoria.txt`.

## Hallazgos

| # | Hallazgo | Registros | Regla de calidad | ¿Quién decide la corrección? | Acción propuesta |
|---|---|---|---|---|---|
| C1 | Posible cliente duplicado | 1 y 7 | Unicidad del correo, sin distinguir mayúsculas | Gerencia Comercial | Confirmar con el cliente si es la misma persona y autorizar la fusión o conservar ambos |
| C2 | RFC incompleto o ausente | 7 y 8 | Formato del RFC | Gerencia Comercial, con facturación | Solicitar al cliente su constancia y corregir con una solicitud aprobada |
| C3 | Correo no válido | 8 | Formato del correo | Gerencia Comercial | Pedir un correo válido; mientras tanto, no usar el registro para notificaciones |
| C4 | Edad imposible | 8 | Edad entre 18 y 120 | Gerencia Comercial | Verificar el dato; si no se obtiene, autorizar que quede vacío |
| C5 | Teléfono, código postal y ciudad inconsistentes | 7 y 8 | Teléfono de 10 dígitos, código postal de 5 y ciudad escrita igual | Gerencia Comercial | Completar los datos y usar un catálogo de ciudades |

C5 no lo detectaron las consultas de la guía: se observa en los valores insertados (teléfono `667`, código postal `8000` y "Culiacan" sin acento). La consulta de completitud mostró 0 registros sin teléfono, aunque uno de ellos no sirve. **Que un dato exista no significa que sea válido.**

No se corrigió ni eliminó ningún registro.

## Preguntas

**1. ¿Por qué el DBA no debe corregir por su cuenta el RFC del registro 7?**

Porque es custodio, no propietario. Sabe que el formato está mal, pero no cuál es el valor correcto. Si copiara el RFC del registro 1 estaría suponiendo que son la misma persona, y un RFC equivocado afecta la facturación.

**2. ¿Qué restricción habría evitado cada hallazgo? ¿Quién debería aprobar agregarla?**

| Hallazgo | Restricción |
|---|---|
| C1 | Índice único sobre `lower(correo)`. Un `UNIQUE (correo)` simple no bastaría, porque distingue mayúsculas |
| C2 | `CHECK` con el patrón del RFC. Para impedir que falte se necesita además `NOT NULL`, porque un `CHECK` acepta los nulos |
| C3 | `CHECK` con el patrón del correo |
| C4 | `CHECK (edad BETWEEN 18 AND 120)` |
| C5 | `CHECK` de longitud y dígitos en teléfono y código postal; tabla de ciudades con llave foránea |

Las aprueba la Gerencia Comercial, porque son reglas del negocio, y el Comité de cambios autoriza aplicarlas en producción. Antes hay que resolver los registros existentes: el índice único no puede crearse mientras haya duplicados, y un `CHECK` solo puede agregarse si se marca como `NOT VALID`, que revisa únicamente los registros nuevos.

**3. Si el DBA corrige un dato, ¿qué mecanismo del LAB-01 dejará evidencia del cambio?**

El disparador `trg_auditoria_clientes`, que guarda en `auditoria.cambios_clientes` el registro completo antes y después, con el usuario y la hora. La bitácora guardará también la sentencia, porque `log_statement` está en `mod`. Ninguno registra **quién autorizó** la corrección; para eso se necesita la solicitud aprobada.

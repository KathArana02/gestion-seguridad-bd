# Actividad 3 — Diccionario de datos operativo

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

Los comentarios se guardaron en el motor con `COMMENT` (`sql/02-comentarios-diccionario.sql`). La tabla y sus 11 columnas tienen descripción.

- Exportación: `evidencias/diccionario-clientes.csv`.
- Captura: `capturas/03-diccionario.png`. Muestra 10 columnas porque `canal_alta` se agregó después, en la Actividad 7. El CSV se exportó al final e incluye las 11.

## Diccionario completado

| Columna | Clasificación | Finalidad | Control aplicado | ¿Cambios auditados? | Regla de calidad |
|---|---|---|---|---|---|
| `id` | Interno | Identificar el registro | Llave primaria; lo genera el sistema | Sí | Único y obligatorio |
| `nombre` | Dato personal, identificador directo | Identificar al cliente | Privilegios por rol | Sí | Obligatorio |
| `correo` | Dato personal | Notificaciones al cliente | Privilegios por rol | Sí | Formato de correo y sin duplicados |
| `telefono` | Dato personal | Atención al cliente | Privilegios por rol | Sí | 10 dígitos |
| `rfc` | Dato personal | Facturación | Privilegios por rol. **La vista enmascarada para soporte no existe en este servidor** | Sí | Formato del RFC |
| `edad` | Dato personal | Analítica agregada | Privilegios por rol | Sí | Entre 18 y 120 |
| `ciudad` | Dato personal indirecto | Logística y analítica | Privilegios por rol | Sí | Nombre según un catálogo |
| `codigo_postal` | Dato personal indirecto | Entregas | Privilegios por rol | Sí | 5 dígitos |
| `fecha_alta` | Interno | Antigüedad del cliente | Valor por defecto del sistema | Sí | No posterior a hoy |
| `segmento` | Interno | Campañas comerciales | Privilegios por rol | Sí | Valor de una lista definida |
| `canal_alta` | Interno | Conocer el origen del registro | Privilegios por rol; cambio CAM-2026-014 | Sí | Valor de una lista definida |

**Control aplicado.** "Privilegios por rol" significa que `app_ventas` consulta y modifica, y `soporte_ana` solo consulta (`E2-privilegios.txt`). La guía menciona una vista enmascarada de la Unidad II; en este servidor `soporte_ana` lee la tabla completa, incluido el RFC. Se registró como hallazgo H-07.

**Cambios auditados.** El disparador guarda el registro completo, así que cubre todas las columnas desde que se creó (L104) y mientras esté habilitado.

**Reglas de calidad.** Salvo la llave primaria, los campos obligatorios y las longitudes máximas, hoy ninguna está aplicada en el motor; por eso entraron los errores de la Actividad 1.

## Preguntas

**1. ¿Qué ventaja tiene guardar el significado en `COMMENT` en lugar de solo en un documento aparte?**

El significado queda junto al dato: se consulta con la misma herramienta, se exporta con los metadatos y se incluye en los respaldos de la base. Un documento aparte se pierde o deja de coincidir con la tabla sin que nadie lo note.

**2. ¿Quedaron registrados los `COMMENT` en la bitácora? ¿Con qué nivel de `log_statement`?**

Sí, los 13. Los 11 iniciales están en las líneas 153 a 163, el de la tabla de solicitudes en la 176 y el de `canal_alta` en la 180. El nivel vigente era `mod`, que incluye todo lo que registra `ddl`. Como `COMMENT` es una sentencia de definición, también se registraría con `ddl`.

**3. ¿Qué información del diccionario debe mantenerse fuera del motor? ¿Por qué?**

Las debilidades conocidas, los detalles de los controles, los ejemplos con datos reales y los acuerdos sobre quién aprobó cada regla. Los comentarios puede leerlos cualquier usuario que se conecte a la base, aunque no tenga permiso sobre la tabla, por lo que nunca deben contener contraseñas ni datos personales.

# Actividad 9 — Comparar los tres escenarios

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

La primera columna se basa en el LAB-01, la segunda en este laboratorio y la tercera en la documentación oficial (REF-U3-04), sin haberse practicado.

| Evento auditable | PostgreSQL (bitácora + disparador) | MongoDB Community (perfilador + bitácora) | MongoDB Enterprise/Atlas (auditoría nativa) |
|---|---|---|---|
| Acceso exitoso | Sí (observado) | Sí (observado) | Documentado, no practicado |
| Acceso fallido | Sí (observado) | Sí (observado) | Documentado, no practicado |
| Cambio de privilegios | Sí (observado): usuario, hora y sentencia | **No.** Las instantáneas detectan el cambio, pero no su autor ni la hora exacta | Documentado, no practicado |
| Cambio de estructura | Sí (observado): usuario, hora y sentencia | Parcial: la bitácora mostró la creación y el borrado de colecciones con su `ctx`, sin el usuario en la línea | Documentado, no practicado |
| Modificación de datos | Sí (observado) | Parcial: solo con el perfilador activo y hasta que se sobrescriba | Documentado, no practicado; requiere `auditAuthorizationSuccess: true` |
| Valor anterior del dato | Sí (observado), con el disparador | No | No confirmado: la página consultada describe el registro de operaciones CRUD y no menciona el valor anterior |
| Lectura de datos sensibles | No con `log_statement = 'mod'` | Parcial: sí con nivel 2; no con el filtro aplicado | Documentado, no practicado; requiere `auditAuthorizationSuccess: true` |
| Cambio de configuración del registro | Sí (observado), con usuario | Parcial: el cambio se registra, pero el usuario se obtiene por correlación de `ctx` | No confirmado con la fuente consultada |

## Interpretación

- **PostgreSQL** fue la opción más completa de lo practicado, porque el disparador conserva el valor anterior y la bitácora registra los privilegios con su autor.
- **MongoDB Community** cubre bien los accesos y registra operaciones si el perfilador está activo, pero no permite atribuir un cambio de privilegios.
- **MongoDB Enterprise y Atlas** (M10 o superior) ofrecen auditoría nativa según su documentación. En este laboratorio no se comprobó su funcionamiento.
- El perfilador y las instantáneas **no son equivalentes** a la auditoría nativa.

# Actividad 15 — Límites: lecturas y volumen

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

```bash
psql "postgresql://soporte_ana:<REDACTED>@127.0.0.1/comercial" -c "SELECT nombre, rfc, telefono FROM clientes WHERE id = 3"
```

```sql
UPDATE clientes SET segmento = 'regular';
```

## Resultado obtenido

| Medición | Resultado |
|---|---|
| Registros modificados por el UPDATE masivo | 5 |
| Líneas del UPDATE en la bitácora | 1 (línea 140) |
| Eventos en la auditoría | DELETE 1, INSERT 1, UPDATE 6 |
| Lecturas de `soporte_ana` registradas | 0 |

Capturas: `capturas/30-lectura-de-soporte.png` y `31-limites.png`.

## Interpretación

- El UPDATE masivo produjo una línea en la bitácora y cinco filas nuevas en la auditoría (los UPDATE pasaron de 1 a 6).
- La bitácora conserva la conexión de `soporte_ana` a las 23:42:43 UTC (líneas 136 a 139), pero no qué consultó. Se puede demostrar que entró, no que leyó el RFC.

## Preguntas

**1. Si `clientes` tuviera un millón de registros, ¿qué ocurriría con la auditoría tras un UPDATE sin WHERE?**

Se insertaría un millón de filas, cada una con el registro completo antes y después. La operación tardaría mucho más, la tabla de auditoría podría crecer más que la propia tabla de clientes y podría llenarse el disco. La bitácora seguiría teniendo una sola línea.

**2. Propón quién podría autorizar la depuración de `auditoria.cambios_clientes`.**

El responsable de auditoría interna junto con el propietario del dato (Gerencia Comercial), con la opinión del área jurídica sobre los plazos. El DBA ejecutaría la depuración y dejaría constancia, pero no debería autorizarla.

**3. ¿Por qué `log_statement = 'all'` puede convertir la bitácora en un nuevo depósito de datos sensibles?**

Porque guarda el texto completo de cada consulta, incluidos los valores que contiene. Una búsqueda como `WHERE rfc = '...'` dejaría ese RFC escrito en un archivo de texto, fuera de los permisos de la base de datos y con copias en cada lugar donde se respalde la bitácora.

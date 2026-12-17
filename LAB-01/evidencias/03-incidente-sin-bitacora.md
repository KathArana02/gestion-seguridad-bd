# Actividad 3 — El incidente sin bitácora

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

Cambio del RFC de María García (id = 3), conectándose por red como la aplicación de ventas:

```bash
psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET rfc = 'GAMA780912XXX' WHERE id = 3"
```

```text
UPDATE 1
```

Búsqueda de evidencia en la sesión de administrador:

```sql
SELECT linea FROM dba.bitacora
WHERE linea ILIKE '%update%' OR linea LIKE '%app_ventas%';
```

```text
 linea
-------
(0 rows)
```

Capturas: `capturas/09-cambio-rfc.png` y `capturas/10-sin-evidencia.png`.

## Interpretación

El RFC cambió de `GAMA780912GHI` a `GAMA780912XXX`, pero la bitácora no contiene el UPDATE ni la conexión de `app_ventas`. El cambio existe y no hay forma de demostrar quién lo hizo ni a qué hora. Es un hueco de evidencia y así debe declararse en la cronología.

## Preguntas

**1. ¿Puedes demostrar quién modificó el RFC?**

No. Yo sé que fue `app_ventas` porque ejecuté el comando, pero el servidor no guardó ninguna prueba.

**2. ¿Puedes demostrar que el cambio no lo hizo `soporte_ana`?**

No con la bitácora. Los permisos actuales indican que `soporte_ana` solo puede leer, por lo que es poco probable, pero eso muestra lo que puede hacer hoy y no lo que ocurrió. Los permisos pudieron ser distintos en ese momento, o el cambio pudo hacerse con otra cuenta.

**3. Los privilegios de la Unidad II, ¿impidieron el cambio? ¿Debían impedirlo?**

No lo impidieron y no debían hacerlo. `app_ventas` tiene permiso de UPDATE porque lo necesita para trabajar. El control de acceso define quién puede modificar, pero no distingue si un cambio permitido es legítimo, un error o un abuso.

**4. ¿Qué tendría que haber estado configurado antes del incidente?**

- `log_connections` y `log_disconnections` en `on`, para saber quién se conectó y desde dónde.
- `log_statement = 'mod'`, para registrar el UPDATE.
- Un `log_line_prefix` con usuario, base de datos, aplicación y cliente.
- Una tabla de auditoría con disparador, para conservar el valor anterior del RFC.

## Conclusión

La auditoría no puede configurarse después para eventos que ya ocurrieron. Lo que no se registró en su momento no puede reconstruirse.

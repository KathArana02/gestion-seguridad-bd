# Actividad 12 — El incidente auditado

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16
- **Script:** `sql/06-campos-modificados.sql`

## Comandos ejecutados

```bash
psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET rfc = 'GAMA780912ZZZ' WHERE id = 3"
psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial" -c "SELECT * FROM auditoria.cambios_clientes"
```

```text
UPDATE 1
ERROR:  permission denied for schema auditoria
```

## Resultado obtenido

| id_evento | momento | usuario_sesion | usuario_efectivo | aplicacion | ip_cliente | operacion | id_cliente |
|---|---|---|---|---|---|---|---|
| 1 | 2026-12-16 23:38:00.262894+00 | app_ventas | postgres | app-ventas-web | 127.0.0.1 | UPDATE | 3 |

| id_evento | campo | antes | despues |
|---|---|---|---|
| 1 | rfc | GAMA780912XYZ | GAMA780912ZZZ |

El mismo cambio aparece en la línea 110 de la bitácora, y el intento de leer la auditoría en las líneas 115 y 116.

Capturas: `capturas/25-cambio-rfc-auditado.png` y `26-valor-antes-y-despues.png`.

## Interpretación

Ahora sí se conoce quién hizo el cambio, cuándo, desde dónde, qué campo modificó y qué valor tenía antes. `usuario_efectivo` es `postgres` porque la función usa `SECURITY DEFINER` y se ejecuta con los privilegios de su propietario. Si la auditoría solo guardara `current_user`, todos los cambios parecerían hechos por `postgres`.

## Preguntas

**1. Compara tu hipótesis de la Actividad 11 con este resultado.**

El resultado es compatible con la hipótesis. `app_ventas` no tiene acceso al esquema `auditoria`, como demuestra el error, y aun así su UPDATE generó un registro. Eso solo fue posible porque la función se ejecutó como `postgres`. Sin `SECURITY DEFINER`, el mismo error de permiso habría ocurrido dentro del disparador y habría cancelado el UPDATE. Este segundo caso no se ejecutó en la práctica; es una deducción.

**2. Escribe la sentencia UPDATE que restauraría el valor anterior.**

```sql
UPDATE clientes SET rfc = 'GAMA780912XYZ' WHERE id = 3;
```

Restaura el valor inmediatamente anterior, que no necesariamente es el correcto: `GAMA780912XYZ` también provenía de un cambio previo. El área propietaria del dato debe confirmar cuál es el RFC válido antes de corregirlo.

**3. ¿Qué columna conserva más valor para una investigación: `aplicacion` o `ip_cliente`? ¿Cuál puede falsificar el cliente con más facilidad?**

`ip_cliente`, porque la obtiene el servidor de la conexión. `aplicacion` la declara el propio cliente y puede escribir cualquier nombre, así que es la más fácil de falsificar. La IP tampoco identifica a una persona: varios usuarios pueden compartir un mismo equipo o un servidor intermedio.

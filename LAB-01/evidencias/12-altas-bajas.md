# Actividad 13 — Altas y bajas

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

```sql
INSERT INTO clientes (nombre, correo, rfc, edad, ciudad, codigo_postal)
VALUES ('Pedro Ruiz', 'pedro.ruiz@example.test', 'RUPE950101AAA', 30, 'Guasave', '81000');
DELETE FROM clientes WHERE nombre = 'Pedro Ruiz';
```

## Resultado obtenido

| id_evento | usuario_sesion | aplicacion | ip_cliente | operacion | id_cliente | rfc_antes | rfc_despues |
|---|---|---|---|---|---|---|---|
| 1 | app_ventas | app-ventas-web | 127.0.0.1 | UPDATE | 3 | GAMA780912XYZ | GAMA780912ZZZ |
| 2 | postgres | psql | | INSERT | 6 | | RUPE950101AAA |
| 3 | postgres | psql | | DELETE | 6 | RUPE950101AAA | |

La tabla `clientes` volvió a tener cinco registros. En la bitácora, el alta está en las líneas 120 y 121 y la baja en la 122.

Captura: `capturas/27-altas-y-bajas.png`.

## Interpretación

El INSERT solo tiene valor posterior y el DELETE solo tiene valor anterior, como se previó en el diseño.

## Preguntas

**1. El cliente Pedro Ruiz ya no existe en `clientes`. ¿Dónde queda evidencia de que existió y de sus datos?**

En `auditoria.cambios_clientes`: el evento 2 conserva sus datos en `valores_despues` y el evento 3 en `valores_antes`. La sentencia INSERT también quedó en la bitácora, con su nombre, correo y RFC.

**2. ¿Por qué `ip_cliente` está vacía en los eventos 2 y 3?**

Porque los hizo el administrador desde el socket local del servidor. `inet_client_addr()` devuelve nulo cuando la conexión no es por red.

**3. La política de retención de la Unidad II pedía eliminar datos cuando ya no fueran necesarios. ¿Qué conflicto aparece? ¿Quién debe resolverlo?**

Borrar al cliente no elimina sus datos personales, porque siguen en la auditoría y en la bitácora. Conservarlos ayuda a demostrar lo ocurrido, pero puede contradecir la obligación de eliminarlos. No debe resolverlo el DBA por su cuenta: corresponde al propietario del dato junto con el área jurídica o de protección de datos, que deben definir un plazo y qué campos se conservan. El DBA aplica la decisión.

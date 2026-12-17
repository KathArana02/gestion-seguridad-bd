# Actividad 6 — Cambios de privilegios y de estructura

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16
- **Script:** `sql/03-privilegios-estructura.sql`

## Resultado obtenido

```sql
SELECT linea FROM dba.bitacora WHERE linea LIKE '%statement:%' ORDER BY num;
```

```text
30 | 23:22:10.052 UTC [116] user=postgres ... statement: REVOKE UPDATE ON clientes FROM soporte_ana;
31 | 23:22:10.090 UTC [116] user=postgres ... statement: GRANT UPDATE ON clientes TO app_ventas;
32 | 23:22:10.092 UTC [116] user=postgres ... statement: ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);
33 | 23:22:25.503 UTC [116] user=postgres ... statement: CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';
34 | 23:22:25.549 UTC [116] user=postgres ... statement: DROP ROLE rol_temporal;
```

Captura: `capturas/16-privilegios-y-secreto.png`, con la contraseña cubierta.

## Interpretación

Las cinco sentencias las ejecutó `postgres` desde una conexión local (`client=[local]`) en la sesión con PID 116. En la bitácora original, la línea 33 muestra la contraseña de `rol_temporal` en texto claro. Eliminar el rol no la borró. En esta entrega se sustituyó por `<REDACTED>`.

En cambio, las contraseñas de `app_ventas` y `soporte_ana` se asignaron con `\password`, que calcula el resumen SCRAM en el cliente y nunca envía la contraseña original al servidor.

## Preguntas

**1. ¿Qué tipo de evento es cada una de las tres primeras sentencias?**

| Sentencia | Tipo |
|---|---|
| `REVOKE UPDATE ...` | Privilegio |
| `GRANT UPDATE ...` | Privilegio |
| `ALTER TABLE ... ADD COLUMN` | Estructura |

**2. ¿Por qué GRANT y REVOKE quedan registrados con `log_statement = 'ddl'`?**

Porque PostgreSQL los clasifica junto con las sentencias de definición. No modifican los registros de la tabla, sino la definición de quién puede usar el objeto.

**3. Si la bitácora contiene contraseñas, ¿quién debería poder leerla?**

Solo el DBA y el personal autorizado de seguridad o auditoría. La bitácora debe tratarse como información confidencial. De acuerdo con la gestión de secretos de la Unidad II, una contraseña que aparece en un registro debe considerarse expuesta y cambiarse, no solo taparse.

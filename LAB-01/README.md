# LAB-01 — Bitácoras y auditoría del dato en PostgreSQL

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Materia:** Gestión de Seguridad y Desempeño de Bases de Datos
- **Fecha de ejecución:** 16 de diciembre de 2026

## Despliegue

| Dato | Valor |
|---|---|
| Motor | PostgreSQL 16.16 |
| Forma de despliegue | Contenedor Docker en Windows |
| Imagen | `postgres:16` |
| Contenedor | `dba-u3-pg` |
| Volumen | `dba_u3_pgdata` |
| Base de datos | `comercial` |
| Cliente | `psql` dentro del contenedor |

```powershell
docker run --name dba-u3-pg -e POSTGRES_PASSWORD=<REDACTED> -e POSTGRES_DB=comercial -v dba_u3_pgdata:/var/lib/postgresql/data -d postgres:16
```

No se publicó el puerto 5432, porque todas las conexiones se hicieron desde dentro del contenedor.

## Contenido

| Ruta | Contenido |
|---|---|
| `informe.md` | Informe y preguntas de reflexión |
| `sql/` | Seis scripts con las sentencias ejecutadas en cada actividad |
| `evidencias/01` a `15` | Resultado, interpretación y preguntas de cada actividad |
| `evidencias/bitacora-lab01.log` | Bitácora exportada, sin la contraseña |
| `evidencias/bitacora-lab01.sha256` | Hash SHA-256 de la bitácora |
| `capturas/` | Capturas de apoyo, con las contraseñas cubiertas |

Las preguntas de la Actividad 11 están al final de `sql/05-funcion-disparador.sql`.

## Comprobar la integridad de la bitácora

```powershell
Get-FileHash evidencias\bitacora-lab01.log -Algorithm SHA256
```

El resultado debe coincidir con el contenido de `evidencias/bitacora-lab01.sha256`.

## Notas

- Las horas de la bitácora están en UTC; la hora local de Sinaloa es 7 horas menos.
- Se agregó `log_rotation_age = 0`, que no está en la guía, para conservar un solo archivo durante la práctica.
- Los datos de clientes son ficticios. Las contraseñas de práctica se sustituyeron por `<REDACTED>`.
- La Parte C (pgaudit) es opcional y no se realizó.

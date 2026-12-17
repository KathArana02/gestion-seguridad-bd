# LAB-02 — Trazabilidad en MongoDB Community

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Materia:** Gestión de Seguridad y Desempeño de Bases de Datos
- **Fecha de ejecución:** 16 de diciembre de 2026

## Despliegue

| Dato | Valor |
|---|---|
| Motor | MongoDB 7.0.50 Community Edition |
| Cliente | mongosh 2.14.4, dentro del contenedor |
| Forma de despliegue | Contenedor Docker en Windows |
| Imagen | `mongo:7` |
| Contenedor | `dba-u3-mongo` |
| Volumen | `dba_u3_mongodata` |
| Autorización | Habilitada con `--auth` |

```powershell
docker run --name dba-u3-mongo -v dba_u3_mongodata:/data/db -d mongo:7 --auth
```

No se publicó el puerto 27017, porque todas las conexiones se hicieron desde dentro del contenedor. Por eso el cliente aparece como 127.0.0.1.

## Limitación principal

MongoDB Community **no tiene auditoría nativa**. El perfilador, la bitácora y las instantáneas de privilegios aportan trazabilidad parcial y no la sustituyen.

## Contenido

| Ruta | Contenido |
|---|---|
| `informe.md` | Informe y preguntas de reflexión |
| `evidencias/01` a `10` | Resultado, interpretación y preguntas de cada actividad |
| `evidencias/system-profile.json` | Estado final del perfilador |
| `evidencias/system-profile-actividad-3.json` | Operaciones `query`, `update` y `remove`, exportadas antes de aplicar el filtro |
| `evidencias/bitacora-mongod.log` | Bitácora exportada antes del reinicio |
| `evidencias/hashes.sha256` | Hash SHA-256 de los tres archivos |
| `scripts/comandos-mongosh.js` | Comandos ejecutados, en orden |
| `capturas/` | Capturas de apoyo, con las contraseñas cubiertas |

## Notas

- Las horas de los registros están en UTC; la hora local de Sinaloa es 7 horas menos.
- Los datos de clientes son ficticios. Las contraseñas de práctica se sustituyeron por `<REDACTED>`.
- La configuración permanente de la Actividad 8 es opcional y no se aplicó.

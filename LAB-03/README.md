# LAB-03 — Políticas prácticas, gobierno de datos y evidencias

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos, Unidad III.

El documento principal es [EXPEDIENTE.md](EXPEDIENTE.md).

## Entorno

| Dato | Valor |
|---|---|
| PostgreSQL | 16.16, contenedor `dba-u3-pg`, el mismo servidor del LAB-01 |
| MongoDB | 7.0.50 Community; se usan las evidencias exportadas en el LAB-02 |
| Forma de despliegue | Contenedores Docker en Windows |

## Contenido

| Ruta | Contenido |
|---|---|
| `EXPEDIENTE.md` | Expediente para auditoría interna |
| `sql/` | Cuatro scripts con las sentencias ejecutadas |
| `politicas/` | Seis políticas prácticas |
| `evidencias/01` a `07` | Resultado, interpretación y preguntas de cada actividad |
| `evidencias/E1` a `E6` | Evidencias técnicas |
| `evidencias/diccionario-clientes.csv` | Diccionario exportado |
| `capturas/` | Capturas de apoyo, con la contraseña cubierta |

## Notas

- Las horas de los registros están en UTC; la hora local de Sinaloa es 7 horas menos.
- Los datos de clientes son ficticios. Las contraseñas se sustituyeron por `<REDACTED>`.
- Los responsables, los plazos y las políticas son propuestas, pendientes de aprobación.
- Los registros con errores de la Actividad 1 se conservaron como hallazgos.

## Comprobar la integridad de la bitácora

```powershell
Get-FileHash evidencias\E5-bitacora-postgresql.log -Algorithm SHA256
```

El resultado debe coincidir con `evidencias/E5-bitacora-postgresql.sha256`.

## Preguntas de reflexión

**1. ¿Por qué el gobierno de datos no es "burocracia" en el contexto del problema inicial de la unidad?**

Porque el problema no se resolvía solo con tecnología. Aun sabiendo qué cuenta cambió el RFC, nadie podía decir si el cambio era correcto, quién debía autorizarlo ni cuál era el valor válido. Un propietario, una regla y un folio responden esas preguntas.

**2. ¿Qué diferencia hay entre el propietario técnico de una tabla en PostgreSQL y el propietario del dato?**

El propietario técnico es el rol que controla el objeto: en este caso `postgres`, que puede modificarlo o eliminarlo. El propietario del dato es el área que decide para qué se usa y quién accede: la Gerencia Comercial. Uno **puede** hacerlo; el otro **debe** decidirlo.

**3. ¿Por qué una política sin evidencia no supera una auditoría?**

Porque solo demuestra una intención. POL-02 dice que habrá un respaldo diario, pero hoy no existe ninguno, así que el expediente lo declara como hallazgo y no como control cumplido.

**4. ¿Qué parte del expediente sería la más difícil de mantener actualizada? ¿Cómo lo resolverías?**

El catálogo y el diccionario, porque cambian con cada columna nueva. Ocurrió en esta práctica: el diccionario tenía 10 columnas y, al agregar `canal_alta`, pasó a tener 11. Lo resolvería exigiendo el `COMMENT` como parte de cada cambio y generando el CSV de forma automática.

**5. ¿Qué hallazgo de tu expediente tiene mayor impacto y por qué?**

H-01, la desactivación de la auditoría por el administrador. Los demás hallazgos se descubren gracias a los controles, pero este permite apagarlos. Si además se alterara la bitácora, no quedaría ninguna prueba.

**6. ¿Por qué documentar una limitación es preferible a ocultarla ante una auditoría?**

Porque una limitación conocida puede aceptarse o corregirse, y una oculta se descubre durante un incidente. Además, si el auditor encuentra algo que no se declaró, dejará de confiar en el resto del expediente.

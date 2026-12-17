# Actividad 8 — Evidencias técnicas del expediente

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

Las evidencias se exportaron dentro del contenedor y se copiaron con `docker cp`, para que PowerShell no cambiara su codificación.

| Evidencia | Archivo | Qué demuestra |
|---|---|---|
| E1 | `E1-configuracion-registro.txt` | Registro activo: conexiones, desconexiones y `log_statement = mod` |
| E2 | `E2-privilegios.txt` | `app_ventas` consulta y modifica; `soporte_ana` solo consulta |
| E3 | `E3-disparadores.txt` | El disparador está habilitado (`O`) |
| E4 | `E4-muestra-auditoria.txt` | Los 10 eventos de la auditoría, solo con metadatos |
| E5 | `E5-bitacora-postgresql.log` y `.sha256` | Bitácora del 16-dic 22:58:23 al 17-dic 02:48:37 UTC |
| E6 | `E6-mongodb/` | Perfilador, bitácora, hashes y comparación del LAB-02 |

**Sin secretos.** La contraseña de la línea 33 se sustituyó antes de salir del servidor. Una búsqueda posterior devolvió 0 coincidencias.

**Integridad.** El hash de E5 se calculó en el contenedor y se comprobó después de copiarlo. Sus primeras 144 líneas son idénticas a las de `bitacora-lab01.log`, exportada en el LAB-01, por lo que esa parte no cambió entre ambas exportaciones. La bitácora no se rotó: un solo archivo cubre todo el periodo.

Captura: `capturas/07-evidencias-tecnicas.png`.

## Preguntas

**1. Compara E2 con la matriz de roles de la Unidad II. ¿Coinciden?**

La matriz de la Unidad II no estuvo disponible, así que no puede afirmarse que coincidan. Hay una diferencia con lo que menciona la guía: se espera una vista enmascarada del RFC para soporte, pero E2 muestra que `soporte_ana` puede leer la tabla `clientes` completa. **Sí es un hallazgo** (H-07), porque tiene más acceso del necesario.

**2. ¿Por qué E4 muestra solo metadatos y no `valores_antes` ni `valores_despues`?**

Porque esas columnas contienen el registro completo del cliente. Para demostrar que el control funciona basta con saber quién, cuándo, qué operación y sobre qué identificador. Si se necesita el valor en una investigación, Auditoría interna lo consulta en la tabla.

**3. ¿Qué evidencia demostraría que E1 estuvo vigente durante todo el periodo revisado y no solo hoy?**

La propia bitácora. Cada recarga deja una línea con el parámetro que cambió: L11 a L16 y L41 a L43. Después de la 43 no hay otro cambio ni un reinicio hasta el final del archivo, lo que indica que la configuración general se mantuvo en `mod` desde las 23:25:13 UTC.

No es una prueba absoluta, porque un superusuario puede apagar el registro solo en su sesión con `SET` y eso no aparece en la bitácora con el nivel `mod`. Para demostrarlo mejor haría falta una copia diaria de E1 guardada por Auditoría interna.

# Actividad 5 — Accesos exitosos y fallidos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comandos ejecutados

```bash
psql "postgresql://app_ventas:incorrecta@127.0.0.1/comercial" -c "SELECT 1"
psql "postgresql://usuario_inexistente:x@127.0.0.1/comercial" -c "SELECT 1"
psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "SELECT count(*) FROM clientes"
```

Los dos primeros fallaron con `password authentication failed`. El tercero respondió `5`.

```sql
SELECT linea FROM dba.bitacora WHERE linea LIKE '%client=127.0.0.1%' ORDER BY num;
```

## Resultado obtenido

| Intento | Hora UTC | PID | Líneas | Resultado |
|---|---|---|---|---|
| `app_ventas`, contraseña incorrecta | 23:20:26.202 | 124 | 19 a 21 | FATAL |
| `usuario_inexistente` | 23:20:36.620 | 126 | 22 a 25 | FATAL |
| `app_ventas`, contraseña correcta | 23:20:49.251 | 129 | 26 a 29 | Autorizado, sesión de 0.053 s |

Capturas: `capturas/14-intentos-de-acceso.png` y `15-accesos-en-bitacora.png`.

## Lectura de una línea campo por campo (líneas 20 y 21)

| Campo | Valor | Significado |
|---|---|---|
| Fecha y hora | 2026-12-16 23:20:26.202 UTC | Momento del rechazo; 16:20:26 hora local |
| PID | 124 | Proceso que atendió el intento; agrupa las líneas 19 a 21 |
| Usuario | app_ventas | Rol que el cliente declaró; no está comprobado |
| Base de datos | comercial | Base a la que intentó entrar |
| Aplicación | [unknown] | El nombre todavía no estaba asignado a la sesión |
| Cliente | 127.0.0.1 | Dirección de origen: el propio equipo, por red |
| Severidad | FATAL | El servidor terminó la sesión |
| Mensaje | password authentication failed | La contraseña no corresponde al rol |
| Regla aplicada | pg_hba.conf línea 119 | Regla `host` de 127.0.0.1 con `scram-sha-256` |

## Preguntas

**1. La bitácora registra el usuario `app_ventas` en el intento fallido. ¿Eso prueba que la aplicación de ventas intentó entrar? ¿Qué prueba realmente?**

No. Prueba que, a esa hora y desde 127.0.0.1, alguien intentó entrar usando el nombre `app_ventas` con una contraseña incorrecta. Pudo ser la aplicación mal configurada, una persona que se equivocó o alguien que intentaba adivinar la contraseña.

**2. ¿Qué información adicional registra PostgreSQL cuando el rol no existe? ¿Por qué aparece en la bitácora y no en el mensaje que recibe el cliente?**

Registra `DETAIL: Role "usuario_inexistente" does not exist`. El cliente solo recibe el mismo mensaje de contraseña incorrecta, porque decirle que el rol no existe le permitiría averiguar cuáles usuarios sí existen. El administrador sí necesita ese detalle para investigar.

**3. ¿Por qué `app=[unknown]` en el intento fallido, pero `app=app-ventas-web` en la desconexión?**

Porque el nombre de la aplicación se aplica a la sesión después de autenticarse. El intento fallido terminó antes de llegar a ese punto. En la desconexión la sesión ya estaba establecida con su nombre. Además, en el intento fallido no se indicó `application_name`.

**4. ¿Qué patrón te haría sospechar de un ataque de fuerza bruta? Escribe la consulta que contaría los intentos fallidos por usuario.**

Muchas líneas `FATAL: password authentication failed` en poco tiempo, desde una misma dirección, contra un usuario o contra varios nombres distintos. Sería más grave si después apareciera un `connection authorized` desde esa dirección.

```sql
SELECT substring(linea from 'user=([^ ]*)') AS usuario,
       substring(linea from 'client=([^ ]*)') AS cliente,
       count(*) AS intentos_fallidos
FROM dba.bitacora
WHERE linea LIKE '%FATAL:%password authentication failed%'
GROUP BY 1, 2
ORDER BY intentos_fallidos DESC;
```

Con la bitácora de esta práctica hay un intento fallido de `app_ventas` y uno de `usuario_inexistente`, ambos desde 127.0.0.1.

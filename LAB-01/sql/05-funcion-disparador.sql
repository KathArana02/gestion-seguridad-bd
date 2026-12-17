-- LAB-01 | Actividad 11: función y disparador de auditoría
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Sesión: administrador (postgres) en la base comercial

CREATE OR REPLACE FUNCTION auditoria.registrar_cambio_cliente()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO auditoria.cambios_clientes (operacion, id_cliente, valores_despues)
    VALUES (TG_OP, NEW.id, to_jsonb(NEW));
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO auditoria.cambios_clientes (operacion, id_cliente, valores_antes, valores_despues)
    VALUES (TG_OP, NEW.id, to_jsonb(OLD), to_jsonb(NEW));
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO auditoria.cambios_clientes (operacion, id_cliente, valores_antes)
    VALUES (TG_OP, OLD.id, to_jsonb(OLD));
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION auditoria.registrar_cambio_cliente() FROM PUBLIC;

CREATE TRIGGER trg_auditoria_clientes
AFTER INSERT OR UPDATE OR DELETE ON clientes
FOR EACH ROW EXECUTE FUNCTION auditoria.registrar_cambio_cliente();

-- Verificación: tgenabled = O significa habilitado
SELECT tgname, tgenabled, tgrelid::regclass FROM pg_trigger WHERE NOT tgisinternal;

/*
Preguntas de la Actividad 11

1. ¿Por qué se ejecuta REVOKE ALL ON FUNCTION ... FROM PUBLIC si el disparador
   seguirá funcionando para app_ventas?
   Porque el permiso EXECUTE se revisa al crear el disparador, no cada vez que se
   dispara. app_ventas puede activarlo con su UPDATE sin tener permiso sobre la
   función. El REVOKE evita que otros roles asocien esta función, que corre con
   privilegios de postgres, a sus propias tablas.

2. ¿Qué pasaría si la función no fuera SECURITY DEFINER? (hipótesis)
   La función correría con los permisos de app_ventas, que no tiene acceso al
   esquema auditoria. El INSERT en la auditoría fallaría y, como ocurre dentro de
   la misma transacción, también se cancelaría el UPDATE de la aplicación.

3. ¿Quedó registrada la creación del esquema, la tabla, la función y el disparador?
   Sí, en las líneas 66, 68, 80 y 104 de la bitácora exportada. log_statement
   valía mod, que incluye todo lo que registra ddl.
*/

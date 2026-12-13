-- 05_triggers.sql  (ejecutar después de 01_tablas_datos.sql)

-- FILA: reglas de negocio antes de guardar
CREATE OR REPLACE TRIGGER trg_valida_muestra
BEFORE INSERT OR UPDATE OR DELETE ON muestra
FOR EACH ROW
DECLARE
  v_rol usuario.rol%TYPE;
BEGIN
  IF (UPDATING OR DELETING) AND :OLD.estado = 'VALIDADA' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Una muestra VALIDADA no se puede modificar ni eliminar');
  END IF;

  IF INSERTING OR UPDATING THEN
    IF :NEW.estado = 'OBSERVADA' AND :NEW.comentario IS NULL THEN
      RAISE_APPLICATION_ERROR(-20002, 'Una muestra OBSERVADA requiere comentario');
    END IF;

    IF :NEW.revisado_por IS NOT NULL THEN
      SELECT rol INTO v_rol FROM usuario WHERE username = :NEW.revisado_por;
      IF v_rol <> 'SUPERVISOR' THEN
        RAISE_APPLICATION_ERROR(-20003, 'Solo un SUPERVISOR puede revisar muestras');
      END IF;
    END IF;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'El usuario revisor no existe');
END;
/

-- FILA: auditoría de cada muestra afectada
CREATE OR REPLACE TRIGGER trg_audita_muestra
AFTER INSERT OR UPDATE OR DELETE ON muestra
FOR EACH ROW
BEGIN
  INSERT INTO log_muestra (id_muestra, accion)
  VALUES (
    CASE WHEN DELETING THEN :OLD.id_muestra ELSE :NEW.id_muestra END,
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END
  );
END;
/

-- SENTENCIA: un registro por operación, sin importar cuántas filas afecte
CREATE OR REPLACE TRIGGER trg_audita_sentencia
AFTER INSERT OR UPDATE OR DELETE ON muestra
BEGIN
  INSERT INTO log_muestra (accion)
  VALUES (CASE WHEN INSERTING THEN 'SENTENCIA_INSERT'
               WHEN UPDATING THEN 'SENTENCIA_UPDATE'
               ELSE 'SENTENCIA_DELETE' END);
END;
/

-- PRUEBAS (ejecutar una por una)
-- UPDATE muestra SET cantidad = cantidad + 1 WHERE estado = 'ENVIADA';
-- UPDATE muestra SET cantidad = 0 WHERE estado = 'VALIDADA';   -- debe fallar
-- SELECT * FROM log_muestra ORDER BY id_log;
-- ROLLBACK;

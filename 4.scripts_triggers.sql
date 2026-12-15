DELIMITER //

CREATE TRIGGER trg_excavacion_fechas_bi
BEFORE INSERT ON Excavacion
FOR EACH ROW
BEGIN
    DECLARE v_ini_camp DATE;
    DECLARE v_fin_camp DATE;

    IF NEW.fechaIntervencionFin IS NOT NULL
       AND NEW.fechaIntervencionFin < NEW.fechaIntervencionInicio THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha de fin de excavacion no puede ser anterior a la de inicio';
    END IF;

    SELECT fechaInicio, fechaFin
    INTO v_ini_camp, v_fin_camp
    FROM Campaña
    WHERE campañaId = NEW.campañaId;

    IF NEW.fechaIntervencionInicio < v_ini_camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La excavacion no puede iniciar antes que su campana';
    END IF;

    IF v_fin_camp IS NOT NULL AND NEW.fechaIntervencionInicio > v_fin_camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La excavacion no puede iniciar despues de finalizar la campana';
    END IF;

    IF NEW.fechaIntervencionFin IS NOT NULL AND v_fin_camp IS NOT NULL
       AND NEW.fechaIntervencionFin > v_fin_camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La excavacion no puede finalizar despues de la campana';
    END IF;
END//

CREATE TRIGGER trg_excavacion_fechas_bu
BEFORE UPDATE ON Excavacion
FOR EACH ROW
BEGIN
    DECLARE v_ini_camp DATE;
    DECLARE v_fin_camp DATE;

    IF NEW.fechaIntervencionFin IS NOT NULL
       AND NEW.fechaIntervencionFin < NEW.fechaIntervencionInicio THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha de fin de excavacion no puede ser anterior a la de inicio';
    END IF;

    SELECT fechaInicio, fechaFin
    INTO v_ini_camp, v_fin_camp
    FROM Campaña
    WHERE campañaId = NEW.campañaId;

    IF NEW.fechaIntervencionInicio < v_ini_camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La excavacion no puede iniciar antes que su campana';
    END IF;

    IF v_fin_camp IS NOT NULL AND NEW.fechaIntervencionInicio > v_fin_camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La excavacion no puede iniciar despues de finalizar la campana';
    END IF;

    IF NEW.fechaIntervencionFin IS NOT NULL AND v_fin_camp IS NOT NULL
       AND NEW.fechaIntervencionFin > v_fin_camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La excavacion no puede finalizar despues de la campana';
    END IF;
END//

CREATE TRIGGER trg_hallazgos_fecha_in
BEFORE INSERT ON Hallazgo
FOR EACH ROW
BEGIN
    DECLARE v_ini_camp DATE;
    DECLARE v_fin_camp DATE;

    IF NEW.fechaDescubrimiento > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de descubrimiento no puede ser posterior a la actual';
    END IF;

    SELECT c.fechaInicio, c.fechaFin
    INTO v_ini_camp, v_fin_camp
    FROM Excavacion e
    INNER JOIN Campaña c ON c.campañaId = e.campañaId
    WHERE e.excavacionId = NEW.excavacionId;

    IF v_ini_camp IS NOT NULL AND NEW.fechaDescubrimiento < v_ini_camp THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de descubrimiento no puede ser anterior al inicio de la campaña';
    END IF;

    IF v_fin_camp IS NOT NULL AND NEW.fechaDescubrimiento > v_fin_camp THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de descubrimiento no puede ser posterior al fin de la campaña';
    END IF;
END//

CREATE TRIGGER trg_hallazgos_fecha_up
BEFORE UPDATE ON Hallazgo
FOR EACH ROW
BEGIN
    DECLARE v_ini_camp DATE;
    DECLARE v_fin_camp DATE;

    IF NEW.fechaDescubrimiento > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de descubrimiento no puede ser posterior a la actual';
    END IF;

    SELECT c.fechaInicio, c.fechaFin
    INTO v_ini_camp, v_fin_camp
    FROM Excavacion e
    INNER JOIN Campaña c ON c.campañaId = e.campañaId
    WHERE e.excavacionId = NEW.excavacionId;

    IF v_ini_camp IS NOT NULL AND NEW.fechaDescubrimiento < v_ini_camp THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de descubrimiento no puede ser anterior al inicio de la campaña';
    END IF;

    IF v_fin_camp IS NOT NULL AND NEW.fechaDescubrimiento > v_fin_camp THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de descubrimiento no puede ser posterior al fin de la campaña';
    END IF;
END//

CREATE TRIGGER trg_restooseo_ubicacion
BEFORE UPDATE ON RestoOseo
FOR EACH ROW
BEGIN
    IF NEW.ubicacionActual IS NULL OR TRIM(NEW.ubicacionActual) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La ubicación actual no puede quedar vacía';
    END IF;

    IF NEW.ubicacionActual = OLD.ubicacionActual THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La nueva ubicación coincide con la ubicación vigente actual';
    END IF;

CREATE TRIGGER trg_exposicion_coherencia_in
BEFORE INSERT ON Exposicion
FOR EACH ROW
BEGIN
    IF NEW.fechafin IS NOT NULL AND NEW.fechafin < NEW.fechaInicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de finalización no puede ser anterior a la fecha de inicio';
    END IF;

    IF NEW.estadoExposicion = 'Activa' AND CURDATE() < NEW.fechaInicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Una exposición no puede figurar como Activa antes de su fecha de inicio';
    END IF;

    IF NEW.estadoExposicion = 'Finalizada'
       AND NEW.fechafin IS NOT NULL
       AND CURDATE() < NEW.fechafin THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Una exposición no puede figurar como Finalizada antes de su fecha de cierre';
    END IF;
END//

CREATE TRIGGER trg_exposicion_coherencia_up
BEFORE UPDATE ON Exposicion
FOR EACH ROW
BEGIN
    IF NEW.fechafin IS NOT NULL AND NEW.fechafin < NEW.fechaInicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de finalización no puede ser anterior a la fecha de inicio';
    END IF;

    IF NEW.estadoExposicion = 'Activa' AND CURDATE() < NEW.fechaInicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Una exposición no puede figurar como Activa antes de su fecha de inicio';
    END IF;

    IF NEW.estadoExposicion = 'Finalizada'
       AND NEW.fechafin IS NOT NULL
       AND CURDATE() < NEW.fechafin THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Una exposición no puede figurar como Finalizada antes de su fecha de cierre';
    END IF;
END//

CREATE TRIGGER trg_medicion_biometrica_bi
BEFORE INSERT ON MedicionBiometrica
FOR EACH ROW
BEGIN
    DECLARE v_lon DECIMAL(12,4);
    DECLARE v_alt DECIMAL(12,4);

    IF NEW.longitud IS NULL OR TRIM(NEW.longitud) = ''
       OR NEW.altura IS NULL OR TRIM(NEW.altura) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La longitud y la altura son obligatorias y deben ser mayores que cero';
    END IF;

    -- Reemplaza comas por punto por si llegan decimales con coma
    SET v_lon = CAST(REPLACE(TRIM(NEW.longitud), ',', '.') AS DECIMAL(12,4));
    SET v_alt = CAST(REPLACE(TRIM(NEW.altura), ',', '.') AS DECIMAL(12,4));

    IF v_lon <= 0 OR v_alt <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las dimensiones deben ser valores numéricos positivos mayores que cero';
    END IF;
END//

CREATE TRIGGER trg_medicion_biometrica_bu
BEFORE UPDATE ON MedicionBiometrica
FOR EACH ROW
BEGIN
    DECLARE v_lon DECIMAL(12,4);
    DECLARE v_alt DECIMAL(12,4);

    IF NEW.restoId <> OLD.restoId THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se puede reasignar una medición biométrica a otro resto';
    END IF;

    IF NEW.longitud IS NULL OR TRIM(NEW.longitud) = ''
       OR NEW.altura IS NULL OR TRIM(NEW.altura) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La longitud y la altura son obligatorias y deben ser mayores que cero';
    END IF;

    SET v_lon = CAST(REPLACE(TRIM(NEW.longitud), ',', '.') AS DECIMAL(12,4));
    SET v_alt = CAST(REPLACE(TRIM(NEW.altura), ',', '.') AS DECIMAL(12,4));

    IF v_lon <= 0 OR v_alt <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las dimensiones deben ser valores numéricos positivos mayores que cero';
    END IF;
END//


CREATE TRIGGER trg_material_excavacion_bi
BEFORE INSERT ON MaterialExcavacion
FOR EACH ROW
BEGIN
    IF NEW.cantidadDisponible IS NULL OR NEW.cantidadDisponible < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cantidad disponible no puede ser nula ni negativa';
    END IF;
END//

CREATE TRIGGER trg_material_excavacion_bu
BEFORE UPDATE ON MaterialExcavacion
FOR EACH ROW
BEGIN
    IF NEW.cantidadDisponible IS NULL OR NEW.cantidadDisponible < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cantidad disponible no puede ser nula ni negativa tras la actualización';
    END IF;
END//


CREATE TRIGGER trg_usuario_identificacion_bi
BEFORE INSERT ON Usuario
FOR EACH ROW
BEGIN
    IF TRIM(NEW.nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El nombre del usuario no puede estar vacío';
    END IF;

    IF TRIM(NEW.dni) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El DNI del usuario no puede estar vacío';
    END IF;
END//

CREATE TRIGGER trg_usuario_identificacion_bu
BEFORE UPDATE ON Usuario
FOR EACH ROW
BEGIN
    IF TRIM(NEW.nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El nombre del usuario no puede estar vacío';
    END IF;

    IF TRIM(NEW.dni) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El DNI del usuario no puede estar vacío';
    END IF;
END//

DELIMITER ;

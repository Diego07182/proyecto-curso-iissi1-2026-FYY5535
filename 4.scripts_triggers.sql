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


CREATE TRIGGER trg_hallazgos_fecha
BEFORE UPDATE ON Hallazgo
FOR EACH ROW
BEGIN
    DECLARE v_ini_camp DATE;
    DECLARE v_fin_camp DATE;

    IF NEW.fechaDescubrimiento > NOW() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de descubrimiento no puede ser posterior a la actual'
    END IF;
        
    SELECT fechaInicio, fechaFin
    INTO v_ini_camp, v_fin_camp
    FROM Campaña
    WHERE campañaId = NEW.campañaId;

     IF v_fin_camp IS NOT NULL AND NEW.fechaDescubrimiento > v_fin_camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha de descubrimiento no podrá ser posterior a la finalización de la intervención correspondiente';
    END IF;

    IF NEW.fechaDescubrimiento IS NOT NULL AND v_ini_Camp IS NOT NULL
       AND NEW.fechaDescubrimiento < v_ini_Camp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha de descubrimiento no podrá ser anterior al inicio de la campaña en la que se produjo';
    END IF;
END
DELIMITER ;

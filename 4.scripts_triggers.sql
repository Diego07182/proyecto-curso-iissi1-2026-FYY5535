DELIMITER //

CREATE OR REPLACE TRIGGER trg_campania_bi
BEFORE INSERT ON Campaña
FOR EACH ROW
BEGIN
	IF NEW.estadoCampaña = 'Finalizada' AND NEW.fechaFin IS NULL THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Una campaña finalizada debe tener fecha de finalización.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_campania_bu
BEFORE UPDATE ON Campaña
FOR EACH ROW
BEGIN
	IF NEW.estadoCampaña = 'Finalizada' AND NEW.fechaFin IS NULL THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Una campaña finalizada debe tener fecha de finalización.';
	END IF;

	IF EXISTS (
		SELECT 1 FROM Excavacion e
		WHERE e.campañaId = NEW.campañaId
		  AND (e.fechaIntervencionInicio < NEW.fechaInicio
		       OR (NEW.fechaFin IS NOT NULL
		           AND (e.fechaIntervencionInicio > NEW.fechaFin
		                OR e.fechaIntervencionFin IS NULL
		                OR e.fechaIntervencionFin > NEW.fechaFin)))
	) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Hay excavaciones de la campaña que quedarían fuera del nuevo periodo.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_excavacion_bi
BEFORE INSERT ON Excavacion
FOR EACH ROW
BEGIN
	CALL sp_validar_fechas_excavacion(NEW.campañaId, NEW.fechaIntervencionInicio, NEW.fechaIntervencionFin);
END//

CREATE OR REPLACE TRIGGER trg_excavacion_bu
BEFORE UPDATE ON Excavacion
FOR EACH ROW
BEGIN
	CALL sp_validar_fechas_excavacion(NEW.campañaId, NEW.fechaIntervencionInicio, NEW.fechaIntervencionFin);

	IF EXISTS (
		SELECT 1 FROM Hallazgo h
		WHERE h.excavacionId = NEW.excavacionId
		  AND (h.fechaDescubrimiento < NEW.fechaIntervencionInicio
		       OR (NEW.fechaIntervencionFin IS NOT NULL
		           AND h.fechaDescubrimiento > NEW.fechaIntervencionFin))
	) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Hay hallazgos de la excavación que quedarían fuera del nuevo periodo.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_hallazgo_bi
BEFORE INSERT ON Hallazgo
FOR EACH ROW
BEGIN
	CALL sp_validar_fechas_hallazgo(NEW.excavacionId, NEW.fechaDescubrimiento);
END//

CREATE OR REPLACE TRIGGER trg_hallazgo_bu
BEFORE UPDATE ON Hallazgo
FOR EACH ROW
BEGIN
	CALL sp_validar_fechas_hallazgo(NEW.excavacionId, NEW.fechaDescubrimiento);
END//

CREATE OR REPLACE TRIGGER trg_restooseo_bi
BEFORE INSERT ON RestoOseo
FOR EACH ROW
BEGIN
	IF NEW.numeroCatalogo IS NULL OR NEW.numeroCatalogo <= 0 THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Todo resto catalogado debe tener un número de catálogo válido (mayor que 0).';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_restooseo_bu
BEFORE UPDATE ON RestoOseo
FOR EACH ROW
BEGIN
	IF NEW.numeroCatalogo IS NULL OR NEW.numeroCatalogo <= 0 THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Todo resto catalogado debe tener un número de catálogo válido (mayor que 0).';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_movimiento_bi
BEFORE INSERT ON MovimientoAlmacen
FOR EACH ROW
BEGIN
	IF EXISTS (
		SELECT 1 FROM MovimientoAlmacen m
		WHERE m.restoId = NEW.restoId
		  AND m.fechaEntrada < COALESCE(NEW.fechaSalida, '9999-12-31')
		  AND NEW.fechaEntrada < COALESCE(m.fechaSalida, '9999-12-31')
	) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El resto ya figura custodiado en un almacén en ese periodo (cierra antes su movimiento vigente).';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_movimiento_bu
BEFORE UPDATE ON MovimientoAlmacen
FOR EACH ROW
BEGIN
	IF EXISTS (
		SELECT 1 FROM MovimientoAlmacen m
		WHERE m.restoId = NEW.restoId
		  AND m.movimientoId <> NEW.movimientoId
		  AND m.fechaEntrada < COALESCE(NEW.fechaSalida, '9999-12-31')
		  AND NEW.fechaEntrada < COALESCE(m.fechaSalida, '9999-12-31')
	) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'La modificación solapa con otro movimiento del mismo resto.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_movimiento_ai
AFTER INSERT ON MovimientoAlmacen
FOR EACH ROW
BEGIN
	IF NEW.fechaSalida IS NULL THEN
		UPDATE RestoOseo
		SET almacenId = NEW.almacenId,
		    ubicacionActual = (SELECT COALESCE(localizacion, CONCAT('Almacén ', NEW.almacenId))
		                       FROM Almacen WHERE almacenId = NEW.almacenId)
		WHERE restoId = NEW.restoId;
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_movimiento_au
AFTER UPDATE ON MovimientoAlmacen
FOR EACH ROW
BEGIN
	IF NEW.fechaSalida IS NULL THEN
		UPDATE RestoOseo
		SET almacenId = NEW.almacenId,
		    ubicacionActual = (SELECT COALESCE(localizacion, CONCAT('Almacén ', NEW.almacenId))
		                       FROM Almacen WHERE almacenId = NEW.almacenId)
		WHERE restoId = NEW.restoId;
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_exposicion_bi
BEFORE INSERT ON Exposicion
FOR EACH ROW
BEGIN
	IF NEW.estadoExposicion = 'Activa' AND NEW.fechaInicio > CURDATE() THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Una exposición no puede estar activa antes de su fecha de inicio.';
	END IF;

	IF NEW.estadoExposicion = 'Finalizada' AND (NEW.fechaFin IS NULL OR NEW.fechaFin > CURDATE()) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Una exposición no puede estar finalizada antes de su fecha de cierre.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_exposicion_bu
BEFORE UPDATE ON Exposicion
FOR EACH ROW
BEGIN
	IF NEW.estadoExposicion = 'Activa' AND NEW.fechaInicio > CURDATE() THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Una exposición no puede estar activa antes de su fecha de inicio.';
	END IF;

	IF NEW.estadoExposicion = 'Finalizada' AND (NEW.fechaFin IS NULL OR NEW.fechaFin > CURDATE()) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Una exposición no puede estar finalizada antes de su fecha de cierre.';
	END IF;

	IF OLD.estadoExposicion = 'Suspendida' AND NEW.estadoExposicion = 'Suspendida'
	   AND (NEW.fechaInicio <> OLD.fechaInicio OR NOT (NEW.fechaFin <=> OLD.fechaFin)) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Una exposición suspendida debe conservar sus fechas.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_medicion_bi
BEFORE INSERT ON MedicionBiometrica
FOR EACH ROW
BEGIN
	IF NOT fn_es_numero_positivo(NEW.longitud) OR NOT fn_es_numero_positivo(NEW.altura) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Las dimensiones deben ser valores numéricos positivos (mayores que 0).';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_medicion_bu
BEFORE UPDATE ON MedicionBiometrica
FOR EACH ROW
BEGIN
	IF NOT fn_es_numero_positivo(NEW.longitud) OR NOT fn_es_numero_positivo(NEW.altura) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Las dimensiones deben ser valores numéricos positivos (mayores que 0).';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_material_bi
BEFORE INSERT ON MaterialExcavacion
FOR EACH ROW
BEGIN
	IF NEW.cantidadDisponible IS NULL OR NEW.cantidadDisponible < 0 THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'La cantidad disponible debe informarse y no puede ser negativa.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_material_bu
BEFORE UPDATE ON MaterialExcavacion
FOR EACH ROW
BEGIN
	IF NEW.cantidadDisponible IS NULL OR NEW.cantidadDisponible < 0 THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'La cantidad disponible debe informarse y no puede ser negativa.';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_usuario_bi
BEFORE INSERT ON Usuario
FOR EACH ROW
BEGIN
	IF NEW.nombre IS NULL OR TRIM(NEW.nombre) = '' THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El nombre del usuario es obligatorio y no puede estar vacío.';
	END IF;

	IF NOT fn_dni_valido(NEW.dni) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El DNI/NIE no es válido (formato o letra de control incorrectos).';
	END IF;
END//

CREATE OR REPLACE TRIGGER trg_usuario_bu
BEFORE UPDATE ON Usuario
FOR EACH ROW
BEGIN
	IF NEW.nombre IS NULL OR TRIM(NEW.nombre) = '' THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El nombre del usuario es obligatorio y no puede estar vacío.';
	END IF;

	IF NOT fn_dni_valido(NEW.dni) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El DNI/NIE no es válido (formato o letra de control incorrectos).';
	END IF;
END//

DELIMITER ;

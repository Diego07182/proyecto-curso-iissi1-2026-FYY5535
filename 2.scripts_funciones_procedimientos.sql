DELIMITER //

CREATE OR REPLACE FUNCTION fn_almacen_vigente(p_restoId INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE v_almacenId INT DEFAULT NULL;

	SELECT almacenId INTO v_almacenId
	FROM MovimientoAlmacen
	WHERE restoId = p_restoId
	  AND fechaSalida IS NULL
	ORDER BY fechaEntrada DESC
	LIMIT 1;

	RETURN v_almacenId;
END//

CREATE OR REPLACE FUNCTION fn_num_restos_museo(p_museoId INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE v_total INT DEFAULT 0;

	SELECT COUNT(*) INTO v_total
	FROM RestoOseo r
	JOIN Almacen a ON a.almacenId = r.almacenId
	WHERE a.museoId = p_museoId;

	RETURN v_total;
END//

CREATE OR REPLACE FUNCTION fn_dias_campania(p_campaniaId INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE v_dias INT DEFAULT NULL;

	SELECT DATEDIFF(COALESCE(fechaFin, CURDATE()), fechaInicio) INTO v_dias
	FROM Campaña
	WHERE campañaId = p_campaniaId;

	RETURN v_dias;
END//

CREATE OR REPLACE FUNCTION fn_es_numero_positivo(p_valor VARCHAR(10))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
	IF p_valor IS NULL THEN
		RETURN TRUE;
	END IF;

	IF p_valor NOT REGEXP '^[0-9]+([.][0-9]+)?$' THEN
		RETURN FALSE;
	END IF;

	RETURN CAST(p_valor AS DECIMAL(10,3)) > 0;
END//

CREATE OR REPLACE FUNCTION fn_dni_valido(p_dni VARCHAR(9))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
	DECLARE v_letras CHAR(23) DEFAULT 'TRWAGMYFPDXBNJZSQVHLCKE';
	DECLARE v_numero VARCHAR(8);
	DECLARE v_dni VARCHAR(9);

	IF p_dni IS NULL THEN
		RETURN FALSE;
	END IF;

	SET v_dni = UPPER(p_dni);

	IF v_dni REGEXP '^[0-9]{8}[A-Z]$' THEN
		SET v_numero = SUBSTRING(v_dni, 1, 8);
	ELSEIF v_dni REGEXP '^[XYZ][0-9]{7}[A-Z]$' THEN
		SET v_numero = CONCAT(
			CASE SUBSTRING(v_dni, 1, 1) WHEN 'X' THEN '0' WHEN 'Y' THEN '1' ELSE '2' END,
			SUBSTRING(v_dni, 2, 7));
	ELSE
		RETURN FALSE;
	END IF;

	RETURN SUBSTRING(v_letras, (CAST(v_numero AS UNSIGNED) MOD 23) + 1, 1) = RIGHT(v_dni, 1);
END//

CREATE OR REPLACE PROCEDURE sp_validar_fechas_excavacion(
	IN p_campaniaId INT,
	IN p_inicio DATE,
	IN p_fin DATE)
BEGIN
	DECLARE v_campInicio DATE;
	DECLARE v_campFin DATE;

	SELECT fechaInicio, fechaFin INTO v_campInicio, v_campFin
	FROM Campaña
	WHERE campañaId = p_campaniaId;

	IF p_fin IS NOT NULL AND p_fin < p_inicio THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'La fecha de fin de la intervención no puede ser anterior a la de inicio.';
	END IF;

	IF p_inicio < v_campInicio THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'La intervención no puede empezar antes del inicio de su campaña.';
	END IF;

	IF v_campFin IS NOT NULL AND (p_inicio > v_campFin OR p_fin IS NULL OR p_fin > v_campFin) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'La intervención debe terminar dentro del periodo de su campaña.';
	END IF;
END//

CREATE OR REPLACE PROCEDURE sp_validar_fechas_hallazgo(
	IN p_excavacionId INT,
	IN p_fecha DATE)
BEGIN
	DECLARE v_excInicio DATE;
	DECLARE v_excFin DATE;
	DECLARE v_campInicio DATE;

	SELECT e.fechaIntervencionInicio, e.fechaIntervencionFin, c.fechaInicio
	INTO v_excInicio, v_excFin, v_campInicio
	FROM Excavacion e
	JOIN Campaña c ON c.campañaId = e.campañaId
	WHERE e.excavacionId = p_excavacionId;

	IF p_fecha > CURDATE() THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'No se admiten fechas de descubrimiento futuras.';
	END IF;

	IF p_fecha < v_campInicio THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El hallazgo no puede ser anterior al inicio de la campaña.';
	END IF;

	IF p_fecha < v_excInicio THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El hallazgo no puede ser anterior al inicio de la excavación.';
	END IF;

	IF v_excFin IS NOT NULL AND p_fecha > v_excFin THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El hallazgo no puede ser posterior a la finalización de la intervención.';
	END IF;
END//

CREATE OR REPLACE PROCEDURE sp_registrar_movimiento(
	IN p_restoId INT,
	IN p_almacenDestinoId INT,
	IN p_fecha DATE,
	IN p_descripcion VARCHAR(150))
BEGIN
	DECLARE v_movimientoActual INT DEFAULT NULL;
	DECLARE v_entradaActual DATE DEFAULT NULL;
	DECLARE v_almacenActual INT DEFAULT NULL;
	DECLARE v_nuevoId INT;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;

	IF NOT EXISTS (SELECT 1 FROM RestoOseo WHERE restoId = p_restoId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El resto indicado no existe.';
	END IF;

	IF NOT EXISTS (SELECT 1 FROM Almacen WHERE almacenId = p_almacenDestinoId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El almacén de destino no existe.';
	END IF;

	START TRANSACTION;

	SELECT movimientoId, fechaEntrada, almacenId
	INTO v_movimientoActual, v_entradaActual, v_almacenActual
	FROM MovimientoAlmacen
	WHERE restoId = p_restoId AND fechaSalida IS NULL
	ORDER BY fechaEntrada DESC
	LIMIT 1;

	IF v_movimientoActual IS NOT NULL THEN
		IF v_almacenActual = p_almacenDestinoId THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El resto ya se encuentra en ese almacén.';
		END IF;

		IF p_fecha <= v_entradaActual THEN
			SIGNAL SQLSTATE '45000'
				SET MESSAGE_TEXT = 'La fecha del traslado debe ser posterior a la fecha de entrada en el almacén actual.';
		END IF;

		UPDATE MovimientoAlmacen
		SET fechaSalida = p_fecha
		WHERE movimientoId = v_movimientoActual;
	END IF;

	SELECT COALESCE(MAX(movimientoId), 0) + 1 INTO v_nuevoId FROM MovimientoAlmacen;

	INSERT INTO MovimientoAlmacen (movimientoId, fechaEntrada, fechaSalida, descripcionMovimiento, restoId, almacenId)
	VALUES (v_nuevoId, p_fecha, NULL, p_descripcion, p_restoId, p_almacenDestinoId);

	COMMIT;
END//

CREATE OR REPLACE PROCEDURE sp_actualizar_stock_material(
	IN p_materialId INT,
	IN p_variacion INT)
BEGIN
	DECLARE v_actual INT DEFAULT NULL;

	IF NOT EXISTS (SELECT 1 FROM MaterialExcavacion WHERE materialId = p_materialId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El material indicado no existe.';
	END IF;

	SELECT cantidadDisponible INTO v_actual
	FROM MaterialExcavacion
	WHERE materialId = p_materialId;

	IF COALESCE(v_actual, 0) + p_variacion < 0 THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'No hay unidades suficientes, la cantidad disponible no puede ser negativa.';
	END IF;

	UPDATE MaterialExcavacion
	SET cantidadDisponible = COALESCE(cantidadDisponible, 0) + p_variacion
	WHERE materialId = p_materialId;
END//

CREATE OR REPLACE PROCEDURE sp_finalizar_campania(
	IN p_campaniaId INT,
	IN p_fechaFin DATE)
BEGIN
	IF NOT EXISTS (SELECT 1 FROM Campaña WHERE campañaId = p_campaniaId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La campaña indicada no existe.';
	END IF;

	UPDATE Campaña
	SET fechaFin = p_fechaFin,
	    estadoCampaña = 'Finalizada'
	WHERE campañaId = p_campaniaId;
END//

CREATE OR REPLACE PROCEDURE sp_cambiar_estado_exposicion(
	IN p_exposicionId INT,
	IN p_estado VARCHAR(20))
BEGIN
	IF p_estado NOT IN ('Planificada', 'Activa', 'Finalizada', 'Suspendida') THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Estado no permitido (Planificada, Activa, Finalizada o Suspendida).';
	END IF;

	IF NOT EXISTS (SELECT 1 FROM Exposicion WHERE exposicionId = p_exposicionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La exposición indicada no existe.';
	END IF;

	UPDATE Exposicion
	SET estadoExposicion = p_estado
	WHERE exposicionId = p_exposicionId;
END//

DELIMITER ;

Delimiter //
  CREATE OR REPLACE PROCEDURE 
	  pNuevoMovimientoAlmacen(resId INT, movId INT, almId INT, nuevaEntrada DATE, nuevaSalida DATE, descripcion TEXT, nuevaUbicacion VARCHAR(150))
  BEGIN
	  UPDATE movimientoalmacen
		  SET fechaSalida = nuevaSalida
		  WHERE movimientoId = movId;
	  UPDATE restooseo
		  SET ubicacionActual = nuevaUbicacion, almacenId = almId
		  WHERE restoId = resId;
	  INSERT INTO movimientoalmacen(fechaEntrada, fechaSalida, descripcionMovimiento, restoId, almacenId)
		  VALUES (nuevaEntrada, NULL, descripcion, resId, almId);
END//


Delimiter //
CREATE OR REPLACE PROCEDURE 
	pActualizacionMaterial(id INT, descuento INT, aumento INT)
BEGIN 
	DECLARE descuentoNuevo, aumentoNuevo INT;
	DECLARE material ROW TYPE OF materialexcavacion;
	SELECT * INTO material
		FROM materialexcavacion
		WHERE materialId = id;
		
	if ((descuento IS NOT NULL AND aumento IS NOT NULL) 
	OR (descuento IS NULL AND aumento IS NULL) OR descuento < 0 OR aumento < 0) then
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Debe introducirse solo un descuento o aumento positivo';
	END if;

	if (descuento IS NOT NULL) then 
		SET descuentoNuevo = material.cantidadDisponible - descuento;
		if (descuentoNuevo >= 0) then
			UPDATE materialexcavacion
				SET cantidadDisponible = descuentoNuevo
				WHERE materialId = id;
		ELSE
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'La nueva cantidad disponible no puede ser negativa';
		END if;
	ELSEIF (aumento IS NOT NULL) then 
		SET aumentoNuevo = material.cantidadDisponible + aumento;
		UPDATE materialexcavacion
			SET cantidadDisponible = aumentoNuevo
			WHERE materialId = id;
	END if;
END//

	
Delimiter //
CREATE OR REPLACE PROCEDURE
	pActualizacionEstadoExposicion()
BEGIN
	UPDATE exposicion
		SET estadoExposicion = 'Finalizada'
		WHERE estadoExposicion IN ('Planificada', 'Activa')
		AND CURDATE() > fechaFin;
	UPDATE exposicion
		SET estadoExposicion = 'Activa'
		WHERE estadoExposicion = 'Planificada'
		AND CURDATE() BETWEEN fechaInicio AND fechaFin;
END//


Delimiter //
CREATE OR REPLACE PROCEDURE
	pCampanaAcabada(id INT, fin DATE)
BEGIN
	if (CURDATE() > fin) then
		UPDATE campana
			SET fechaFin = fin,
			estadoCampaña = 'Finalizada'
			WHERE campañaId = id;
	ELSE 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'La fecha final debe de ser menor que la fecha actual';
	END if;
END//

Delimiter //
CREATE OR REPLACE PROCEDURE 
	pExcavacionAcabada(id int, fin date)
BEGIN 
	if (CURDATE() > fin) then
		UPDATE excavacion
			SET fechaIntervencionFin = fin
			WHERE excavacionId = id;
	ELSE 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'La fecha final debe de ser menor que la fecha actual';
	END if;
END//

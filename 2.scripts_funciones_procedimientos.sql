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

	if (descuento IS NOT NULL) then 
		SET descuentoNuevo = material.cantidadDisponible - descuento;
		if (descuentoNuevo >= 0) then
			UPDATE materialexcavacion
				SET cantidadDisponible = descuentoNuevo
				WHERE materialId = id;
		END if;
	END if;
	
	if (aumento IS NOT NULL) then 
		SET aumentoNuevo = material.cantidadDisponible + aumento;
		UPDATE materialexcavacion
			SET cantidadDisponible = aumentoNuevo
			WHERE materialId = id;
	END if;
END//

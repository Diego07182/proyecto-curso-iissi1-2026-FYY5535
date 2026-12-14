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

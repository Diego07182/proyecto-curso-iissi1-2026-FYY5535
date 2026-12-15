DELIMITER //

CREATE OR REPLACE PROCEDURE sp_informe_museos()
BEGIN
	DECLARE v_museoId INT;
	DECLARE v_nombre VARCHAR(100);
	DECLARE v_almacenes INT;
	DECLARE v_restos INT;
	DECLARE v_fin BOOLEAN DEFAULT FALSE;

	DECLARE cur_museos CURSOR FOR
		SELECT i.institucionId, i.nombre
		FROM Museo m
		JOIN Institucion i ON i.institucionId = m.institucionId
		ORDER BY i.nombre;

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

	DROP TEMPORARY TABLE IF EXISTS tmp_informe_museos;
	CREATE TEMPORARY TABLE tmp_informe_museos (
		museoId INT,
		nombre VARCHAR(100),
		numAlmacenes INT,
		numRestos INT
	);

	OPEN cur_museos;

	bucle: LOOP
		FETCH cur_museos INTO v_museoId, v_nombre;
		IF v_fin THEN
			LEAVE bucle;
		END IF;

		SELECT COUNT(*) INTO v_almacenes FROM Almacen WHERE museoId = v_museoId;
		SET v_restos = fn_num_restos_museo(v_museoId);

		INSERT INTO tmp_informe_museos VALUES (v_museoId, v_nombre, v_almacenes, v_restos);
	END LOOP bucle;

	CLOSE cur_museos;

	SELECT * FROM tmp_informe_museos ORDER BY numRestos DESC;
	DROP TEMPORARY TABLE tmp_informe_museos;
END//

CREATE OR REPLACE PROCEDURE sp_finalizar_campanias_vencidas()
BEGIN
	DECLARE v_campaniaId INT;
	DECLARE v_cerradas INT DEFAULT 0;
	DECLARE v_fin BOOLEAN DEFAULT FALSE;

	DECLARE cur_vencidas CURSOR FOR
		SELECT campañaId
		FROM Campaña
		WHERE estadoCampaña = 'Activa'
		  AND fechaFin IS NOT NULL
		  AND fechaFin < CURDATE();

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

	OPEN cur_vencidas;

	bucle: LOOP
		FETCH cur_vencidas INTO v_campaniaId;
		IF v_fin THEN
			LEAVE bucle;
		END IF;

		UPDATE Campaña SET estadoCampaña = 'Finalizada' WHERE campañaId = v_campaniaId;
		SET v_cerradas = v_cerradas + 1;
	END LOOP bucle;

	CLOSE cur_vencidas;

	SELECT v_cerradas AS campañasCerradas;
END//

DELIMITER ;

SET @paisRegion   = 'España';
SET @especie      = 'Turiasaurus riodevensis';
SET @yacimientoId = 1;
SET @desde        = '2024-01-01';
SET @hasta        = '2025-12-31';
SET @exposicionId = 1;
SET @restoId      = 3;
SET @campaniaId   = 3;
SET @excavacionId = 1;

SELECT y.yacimientoId, y.nombre, y.localizacion, y.descripcion,
       COUNT(DISTINCT c.campañaId)    AS numCampañas,
       COUNT(DISTINCT e.excavacionId) AS numExcavaciones
FROM Yacimiento y
LEFT JOIN Campaña c    ON c.yacimientoId = y.yacimientoId
LEFT JOIN Excavacion e ON e.campañaId = c.campañaId
GROUP BY y.yacimientoId, y.nombre, y.localizacion, y.descripcion
ORDER BY y.nombre;

SELECT c.campañaId, c.fechaInicio, c.fechaFin, c.estadoCampaña, c.objetivos,
       y.nombre AS yacimiento,
       GROUP_CONCAT(u.nombre ORDER BY u.nombre SEPARATOR ', ') AS participantes
FROM Campaña c
JOIN Yacimiento y ON y.yacimientoId = c.yacimientoId
LEFT JOIN ParticipacionCampaña p ON p.campañaId = c.campañaId
LEFT JOIN Usuario u ON u.usuarioId = p.usuarioId
GROUP BY c.campañaId, c.fechaInicio, c.fechaFin, c.estadoCampaña, c.objetivos, y.nombre
ORDER BY c.fechaInicio;

SELECT DISTINCT u.usuarioId, u.nombre, u.perfilProfesional, c.campañaId
FROM Yacimiento y
JOIN Campaña c ON c.yacimientoId = y.yacimientoId
JOIN ParticipacionCampaña p ON p.campañaId = c.campañaId
JOIN Usuario u ON u.usuarioId = p.usuarioId
WHERE y.yacimientoId = @yacimientoId
ORDER BY u.nombre;

SELECT h.hallazgoId, h.fechaDescubrimiento, h.contextoOriginal,
       e.excavacionId, e.localizacionConcreta
FROM Hallazgo h
JOIN Excavacion e ON e.excavacionId = h.excavacionId
ORDER BY h.fechaDescubrimiento;

SELECT h.hallazgoId, h.fechaDescubrimiento, h.contextoOriginal,
       y.nombre AS yacimiento, y.localizacion,
       c.campañaId, e.excavacionId, e.localizacionConcreta
FROM Hallazgo h
JOIN Excavacion e ON e.excavacionId = h.excavacionId
JOIN Campaña c    ON c.campañaId = e.campañaId
JOIN Yacimiento y ON y.yacimientoId = c.yacimientoId
ORDER BY y.nombre, h.fechaDescubrimiento;

SELECT r.restoId, r.numeroCatalogo, r.descripcion, r.estadoConservacion, r.ubicacionActual,
       r.hallazgoId, t.nivelTaxonomico, t.estadoIdentificacion
FROM RestoOseo r
LEFT JOIN ClasificacionTaxonomica t ON t.restoId = r.restoId
ORDER BY r.numeroCatalogo;

SELECT t.taxonomiaId, r.numeroCatalogo, t.nivelTaxonomico, t.estadoIdentificacion
FROM ClasificacionTaxonomica t
JOIN RestoOseo r ON r.restoId = t.restoId
ORDER BY t.estadoIdentificacion, r.numeroCatalogo;

SELECT r.numeroCatalogo,
       p.descripcion AS patologia, p.localizacionAtomica,
       m.longitud, m.altura, m.datosMetricos
FROM RestoOseo r
LEFT JOIN Patologia p         ON p.restoId = r.restoId
LEFT JOIN MedicionBiometrica m ON m.restoId = r.restoId
WHERE p.patologiaId IS NOT NULL OR m.medicionId IS NOT NULL
ORDER BY r.numeroCatalogo;

SELECT i.institucionId, i.nombre, i.telefono, m.colecciones, m.espaciosExpositivos
FROM Museo m
JOIN Institucion i ON i.institucionId = m.institucionId
ORDER BY i.nombre;

SELECT a.almacenId, a.localizacion, i.nombre AS museo, COUNT(r.restoId) AS restosCustodiados
FROM Almacen a
JOIN Institucion i ON i.institucionId = a.museoId
LEFT JOIN RestoOseo r ON r.almacenId = a.almacenId
GROUP BY a.almacenId, a.localizacion, i.nombre
ORDER BY a.almacenId;

SELECT i.institucionId, i.nombre, i.telefono,
       COUNT(DISTINCT u.usuarioId)  AS personalVinculado,
       COUNT(DISTINCT p.campañaId)  AS campañasConParticipacion
FROM Empresa em
JOIN Institucion i ON i.institucionId = em.institucionId
LEFT JOIN Usuario u ON u.institucionId = i.institucionId
LEFT JOIN ParticipacionCampaña p ON p.usuarioId = u.usuarioId
GROUP BY i.institucionId, i.nombre, i.telefono
ORDER BY i.nombre;

SELECT e.excavacionId, e.localizacionConcreta, e.fechaIntervencionInicio, e.fechaIntervencionFin,
       e.campañaId, COUNT(h.hallazgoId) AS numHallazgos
FROM Excavacion e
LEFT JOIN Hallazgo h ON h.excavacionId = e.excavacionId
GROUP BY e.excavacionId, e.localizacionConcreta, e.fechaIntervencionInicio, e.fechaIntervencionFin, e.campañaId
ORDER BY e.excavacionId;

SELECT mt.materialId, mt.descripcion, mt.cantidadDisponible, e.localizacionConcreta AS excavacion
FROM MaterialExcavacion mt
JOIN Excavacion e ON e.excavacionId = mt.excavacionId
ORDER BY mt.cantidadDisponible;

SELECT u.usuarioId, u.nombre, u.perfilProfesional
FROM Excavacion e
JOIN ParticipacionCampaña p ON p.campañaId = e.campañaId
JOIN Usuario u ON u.usuarioId = p.usuarioId
WHERE e.excavacionId = @excavacionId
ORDER BY u.nombre;

SELECT u.usuarioId, u.nombre, u.dni, u.perfilProfesional,
       i.nombre AS institucion,
       CASE WHEN m.institucionId IS NOT NULL THEN 'Museo'
            WHEN em.institucionId IS NOT NULL THEN 'Empresa'
            ELSE 'Sin clasificar' END AS tipoInstitucion
FROM Usuario u
JOIN Institucion i ON i.institucionId = u.institucionId
LEFT JOIN Museo m    ON m.institucionId = i.institucionId
LEFT JOIN Empresa em ON em.institucionId = i.institucionId
ORDER BY i.nombre, u.nombre;

SELECT x.exposicionId, x.nombre, x.fechaInicio, x.fechaFin, x.estadoExposicion,
       i.nombre AS museo, COUNT(xr.restoId) AS restosExhibidos
FROM Exposicion x
JOIN Institucion i ON i.institucionId = x.museoId
LEFT JOIN Exposicion_RestoOseo xr ON xr.exposicionId = x.exposicionId
GROUP BY x.exposicionId, x.nombre, x.fechaInicio, x.fechaFin, x.estadoExposicion, i.nombre
ORDER BY x.fechaInicio;

SELECT x.nombre AS exposicion, i.nombre AS museo, m.espaciosExpositivos
FROM Exposicion x
JOIN Museo m ON m.institucionId = x.museoId
JOIN Institucion i ON i.institucionId = m.institucionId
ORDER BY i.nombre, x.nombre;

SELECT r.numeroCatalogo, t.nivelTaxonomico, y.nombre AS yacimiento, y.localizacion
FROM RestoOseo r
JOIN ClasificacionTaxonomica t ON t.restoId = r.restoId
JOIN Hallazgo h   ON h.hallazgoId = r.hallazgoId
JOIN Excavacion e ON e.excavacionId = h.excavacionId
JOIN Campaña c    ON c.campañaId = e.campañaId
JOIN Yacimiento y ON y.yacimientoId = c.yacimientoId
WHERE t.nivelTaxonomico LIKE 'Dinosauria%'
  AND y.localizacion LIKE CONCAT('%', @paisRegion, '%')
ORDER BY r.numeroCatalogo;

SELECT i.institucionId, i.nombre, COUNT(r.restoId) AS numFosiles
FROM Museo m
JOIN Institucion i ON i.institucionId = m.institucionId
LEFT JOIN Almacen a ON a.museoId = m.institucionId
LEFT JOIN RestoOseo r ON r.almacenId = a.almacenId
GROUP BY i.institucionId, i.nombre
ORDER BY numFosiles DESC;

SELECT r.numeroCatalogo, y.nombre AS yacimiento, h.fechaDescubrimiento,
       r.estadoConservacion, t.estadoIdentificacion
FROM ClasificacionTaxonomica t
JOIN RestoOseo r  ON r.restoId = t.restoId
JOIN Hallazgo h   ON h.hallazgoId = r.hallazgoId
JOIN Excavacion e ON e.excavacionId = h.excavacionId
JOIN Campaña c    ON c.campañaId = e.campañaId
JOIN Yacimiento y ON y.yacimientoId = c.yacimientoId
WHERE t.nivelTaxonomico LIKE CONCAT('%', @especie, '%')
ORDER BY r.numeroCatalogo;

SELECT h.hallazgoId, h.fechaDescubrimiento, e.excavacionId, e.localizacionConcreta
FROM Hallazgo h
JOIN Excavacion e ON e.excavacionId = h.excavacionId
JOIN Campaña c    ON c.campañaId = e.campañaId
WHERE c.yacimientoId = @yacimientoId
  AND h.fechaDescubrimiento BETWEEN @desde AND @hasta
ORDER BY h.fechaDescubrimiento;

SELECT x.nombre AS exposicion, r.numeroCatalogo, r.descripcion, r.ubicacionActual
FROM Exposicion_RestoOseo xr
JOIN Exposicion x ON x.exposicionId = xr.exposicionId
JOIN RestoOseo r  ON r.restoId = xr.restoId
WHERE xr.exposicionId = @exposicionId
ORDER BY r.numeroCatalogo;

SELECT mv.movimientoId, mv.fechaEntrada, mv.fechaSalida, mv.descripcionMovimiento,
       a.localizacion AS almacen,
       CASE WHEN mv.fechaSalida IS NULL THEN 'Vigente' ELSE 'Histórico' END AS situacion
FROM MovimientoAlmacen mv
JOIN Almacen a ON a.almacenId = mv.almacenId
WHERE mv.restoId = @restoId
ORDER BY mv.fechaEntrada;

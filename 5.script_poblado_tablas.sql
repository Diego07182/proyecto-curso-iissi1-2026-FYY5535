INSERT INTO Institucion (institucionId, nombre, telefono) VALUES
	(1, 'Museo de Ciencias Naturales de Madrid', '914111328'),
	(2, 'Museo de Paleontología de Teruel', '978000111'),
	(3, 'Paleoservicios Ibéricos S.L.', '955123456'),
	(4, 'GeoExcava Patagonia S.A.', '+54299112233');

INSERT INTO Museo (institucionId, colecciones, espaciosExpositivos) VALUES
	(1, 'Vertebrados del Mesozoico, Paleobotánica ibérica', 'Sala Cretácico; Sala Jurásico; Galería de aves fósiles'),
	(2, 'Dinosaurios del Jurásico Superior, Reptiles marinos', 'Sala Turiasaurus; Sala Mesozoico');

INSERT INTO Empresa (institucionId) VALUES (3), (4);

INSERT INTO Usuario (usuarioId, nombre, dni, perfilProfesional, institucionId) VALUES
	(1, 'Marta Ortega Ruiz', '28451973F', 'Paleontólogo de campo', 3),
	(2, 'Javier Salas León', '30127845F', 'Paleontólogo de campo', 3),
	(3, 'Lucía Navarro Gil', '45209316X', 'Preparador paleontólogo', 1),
	(4, 'Pablo Herrera Díaz', '52874601Q', 'Conservador de colecciones', 1),
	(5, 'Elena Vidal Costa', '77312984W', 'Investigador científico', 2),
	(6, 'Sergio Montes Rey', '31965472A', 'Museógrafo', 2),
	(7, 'Carmen Ibáñez Soto', '48120753S', 'Administrador de la base de datos', 1),
	(8, 'Andrés Quiroga Paz', '29684105Y', 'Paleontólogo de campo', 4);

INSERT INTO Yacimiento (yacimientoId, nombre, localizacion, descripcion) VALUES
	(1, 'Las Hoyas', 'Cuenca, España', 'Calizas lacustres del Cretácico Inferior con fósiles excepcionalmente conservados.'),
	(2, 'Riodeva Sur', 'Teruel, España', 'Arcillas y areniscas fluviales del Jurásico Superior ricas en dinosaurios saurópodos.'),
	(3, 'Cerro del Dragón', 'Neuquén, Argentina', 'Formación de areniscas rojas del Cretácico Superior con grandes dinosaurios.');

INSERT INTO Campaña (campañaId, fechaInicio, fechaFin, objetivos, estadoCampaña, yacimientoId) VALUES
	(1, '2024-06-01', '2024-09-15', 'Prospección inicial y localización de restos de ornitópodos.', 'Finalizada', 1),
	(2, '2025-06-01', '2025-09-30', 'Ampliación de la zona excavada y recuperación de aves enantiornites.', 'Finalizada', 1),
	(3, '2025-03-10', '2025-11-30', 'Estudio estratigráfico y extracción de saurópodos.', 'Finalizada', 2),
	(4, '2026-09-01', NULL, 'Localización de titanosaurios y terópodos abelisáuridos.', 'Activa', 3),
	(5, '2026-03-01', '2026-06-30', 'Segunda fase de extracción en el sector sur.', 'Finalizada', 2);

INSERT INTO ParticipacionCampaña (usuarioId, campañaId) VALUES
	(1, 1), (2, 1), (1, 2), (5, 2), (2, 3), (8, 3), (3, 3),
	(8, 4), (3, 4), (1, 5), (2, 5);

INSERT INTO Excavacion (excavacionId, localizacionConcreta, fechaIntervencionInicio, fechaIntervencionFin, campañaId) VALUES
	(1, 'Sector A, cuadrícula 3', '2024-06-10', '2024-08-30', 1),
	(2, 'Sector B, cuadrícula 1', '2024-07-01', '2024-09-10', 1),
	(3, 'Sector A, cuadrícula 7', '2025-06-15', '2025-09-20', 2),
	(4, 'Sector Norte', '2025-04-01', '2025-10-31', 3),
	(5, 'Ladera Este', '2026-09-10', NULL, 4),
	(6, 'Sector Sur', '2026-03-15', '2026-06-20', 5);

INSERT INTO MaterialExcavacion (materialId, descripcion, cantidadDisponible, excavacionId) VALUES
	(1, 'Martillo geológico', 6, 1),
	(2, 'Cinceles de punta fina', 24, 1),
	(3, 'Consolidante acrílico (botes de 1 l)', 12, 2),
	(4, 'Vendas de escayola', 40, 3),
	(5, 'Brochas de limpieza', 15, 4),
	(6, 'Cuadrícula de medición 1x1 m', 8, 5),
	(7, 'Cámara fotográfica de campo', 2, 5),
	(8, 'Tamices de sedimento', 5, 6);

INSERT INTO Hallazgo (hallazgoId, fechaDescubrimiento, contextoOriginal, excavacionId) VALUES
	(1, '2024-07-02', 'Estrato de caliza laminada, nivel 4.', 1),
	(2, '2024-07-20', 'Estrato de caliza laminada, nivel 5, junto a restos vegetales.', 1),
	(3, '2024-08-05', 'Margas grises, contacto con nivel carbonatado.', 2),
	(4, '2025-07-11', 'Caliza micrítica, nivel 2.', 3),
	(5, '2025-05-14', 'Arcillas rojas con cantos de cuarcita.', 4),
	(6, '2025-08-22', 'Arenisca de grano fino, base del canal.', 4),
	(7, '2026-09-25', 'Arenisca roja masiva, techo de la formación.', 5),
	(8, '2026-10-18', 'Arenisca roja con estratificación cruzada.', 5),
	(9, '2026-04-02', 'Arcillas verdosas, nivel de inundación.', 6),
	(10, '2026-05-12', 'Arenisca con bioturbación.', 6);

INSERT INTO Almacen (almacenId, localizacion, museoId) VALUES
	(1, 'C/ José Gutiérrez Abascal 2, Madrid', 1),
	(2, 'Polígono Los Olmos, nave 4, Madrid', 1),
	(3, 'Av. de Sagunto 10, Teruel', 2);

INSERT INTO RestoOseo (restoId, descripcion, ubicacionActual, estadoConservacion, numeroCatalogo, hallazgoId, almacenId) VALUES
	(1, 'Fémur izquierdo casi completo.', 'C/ José Gutiérrez Abascal 2, Madrid', 'Bueno, ligera fractura en la epífisis.', 1001, 1, 1),
	(2, 'Vértebra dorsal.', 'C/ José Gutiérrez Abascal 2, Madrid', 'Regular, desgaste superficial.', 1002, 2, 1),
	(3, 'Húmero de ave con impresiones de plumas.', 'Polígono Los Olmos, nave 4, Madrid', 'Excelente.', 1003, 3, 2),
	(4, 'Cráneo parcial de terópodo pequeño.', 'Av. de Sagunto 10, Teruel', 'Bueno.', 1004, 4, 3),
	(5, 'Vértebra cervical de saurópodo.', 'Av. de Sagunto 10, Teruel', 'Bueno, consolidada.', 1005, 5, 3),
	(6, 'Osteodermo de cocodriliforme.', 'Av. de Sagunto 10, Teruel', 'Regular.', 1006, 6, 3),
	(7, 'Fémur de titanosaurio (fragmento).', 'Polígono Los Olmos, nave 4, Madrid', 'Frágil, en jacket de escayola.', 1007, 7, 2),
	(8, 'Cráneo de terópodo abelisáurido.', 'C/ José Gutiérrez Abascal 2, Madrid', 'Muy bueno.', 1008, 8, 1),
	(9, 'Caparazón fragmentado de tortuga.', 'Av. de Sagunto 10, Teruel', 'Malo, muy fragmentado.', 1009, 9, 3),
	(10, 'Fémur derecho de saurópodo.', 'Polígono Los Olmos, nave 4, Madrid', 'Bueno.', 1010, 10, 2);

INSERT INTO MovimientoAlmacen (movimientoId, fechaEntrada, fechaSalida, descripcionMovimiento, restoId, almacenId) VALUES
	(1, '2024-09-20', NULL, 'Ingreso inicial tras la campaña', 1, 1),
	(2, '2024-09-20', NULL, 'Ingreso inicial tras la campaña', 2, 1),
	(3, '2024-09-25', '2025-03-01', 'Ingreso inicial tras la campaña', 3, 1),
	(4, '2025-03-01', NULL, 'Traslado por restauración', 3, 2),
	(5, '2025-10-01', NULL, 'Ingreso inicial tras la campaña', 4, 3),
	(6, '2025-11-05', NULL, 'Ingreso inicial tras la campaña', 5, 3),
	(7, '2025-11-05', '2026-02-01', 'Ingreso inicial tras la campaña', 6, 2),
	(8, '2026-02-01', NULL, 'Traslado al museo de origen', 6, 3),
	(9, '2026-10-05', NULL, 'Ingreso inicial tras la campaña', 7, 2),
	(10, '2026-10-25', '2026-11-15', 'Ingreso inicial tras la campaña', 8, 2),
	(11, '2026-11-15', NULL, 'Traslado para exposición', 8, 1),
	(12, '2026-07-01', NULL, 'Ingreso inicial tras la campaña', 9, 3),
	(13, '2026-07-01', NULL, 'Ingreso inicial tras la campaña', 10, 2);

INSERT INTO ClasificacionTaxonomica (taxonomiaId, nivelTaxonomico, estadoIdentificacion, restoId) VALUES
	(1, 'Dinosauria > Ornithopoda > Iguanodon bernissartensis', 'Confirmada', 1),
	(2, 'Dinosauria > Ornithopoda > Iguanodon bernissartensis', 'Provisional', 2),
	(3, 'Aves > Enantiornithes > Concornis lacustris', 'Confirmada', 3),
	(4, 'Dinosauria > Theropoda > Pelecanimimus polyodon', 'Confirmada', 4),
	(5, 'Dinosauria > Sauropoda > Turiasaurus riodevensis', 'Confirmada', 5),
	(6, 'Crocodylomorpha > Goniopholididae', 'Provisional', 6),
	(7, 'Dinosauria > Sauropoda > Titanosauria > Patagotitan mayorum', 'Confirmada', 7),
	(8, 'Dinosauria > Theropoda > Abelisauridae > Carnotaurus sastrei', 'Confirmada', 8),
	(9, 'Testudines > Pleurodira', 'Provisional', 9),
	(10, 'Dinosauria > Sauropoda > Turiasaurus riodevensis', 'Provisional', 10);

INSERT INTO Patologia (patologiaId, descripcion, localizacionAtomica, restoId) VALUES
	(1, 'Fractura consolidada con callo óseo.', 'Epífisis distal del fémur izquierdo', 1),
	(2, 'Lesión inflamatoria compatible con osteomielitis.', 'Cara ventral de la vértebra cervical', 5),
	(3, 'Marcas de mordedura de otro terópodo.', 'Región maxilar izquierda', 8),
	(4, 'Exostosis (crecimiento óseo anómalo).', 'Diáfisis del fémur derecho', 10);

INSERT INTO MedicionBiometrica (medicionId, longitud, altura, datosMetricos, restoId) VALUES
	(1, '85.5', '22.0', 'Escaneo 3D: fem_1001.obj; tabla de medidas: fem_1001.csv', 1),
	(2, '60', '18', 'Tabla de medidas: vert_1002.csv', 2),
	(3, '4.2', '1.1', 'Fotogrametría: humero_1003.zip', 3),
	(4, '120', '35.5', 'Escaneo 3D: craneo_1004.obj', 4),
	(5, '150.0', '40', 'Tabla de medidas: vert_1005.csv', 5),
	(6, '210', '60.5', 'Escaneo 3D: fem_1007.obj', 7),
	(7, '95', '30', 'Escaneo 3D: craneo_1008.obj; tabla: craneo_1008.csv', 8),
	(8, '130', '38', 'Tabla de medidas: fem_1010.csv', 10);

INSERT INTO Exposicion (exposicionId, nombre, fechaInicio, fechaFin, estadoExposicion, museoId) VALUES
	(1, 'Gigantes del Cretácico', '2025-04-01', '2026-03-31', 'Finalizada', 1),
	(2, 'Reptiles y tortugas del Mesozoico', '2026-10-01', '2027-06-30', 'Activa', 2),
	(3, 'Dinosaurios de la Patagonia', '2027-02-01', '2027-08-01', 'Planificada', 1),
	(4, 'Fósiles de Las Hoyas y Riodeva', '2026-05-01', '2026-11-30', 'Suspendida', 2);

INSERT INTO Exposicion_RestoOseo (exposicionId, restoId) VALUES
	(1, 1), (1, 2), (1, 3),
	(2, 6), (2, 9),
	(3, 7), (3, 8),
	(4, 4), (4, 5), (4, 10);

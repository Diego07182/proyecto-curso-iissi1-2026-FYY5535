CREATE TABLE Institucion(
	institucionId INT NOT NULL,
	nombre VARCHAR(20),
	telefono INT,
	PRIMARY KEY(institucionId),
	UNIQUE(nombre, telefono)
	);
	
CREATE TABLE Museo(
	institucionId INT NOT NULL,
	colecciones TEXT,
	espaciosExpositivos TEXT,
	PRIMARY KEY(institucionId),
	FOREIGN KEY(institucionId)
		REFERENCES Institucion(institucionId)
	);
	
CREATE TABLE Empresa(
	institucionId INT NOT null,
	PRIMARY KEY(institucionId),
	FOREIGN KEY(institucionId)
		REFERENCES Institucion(institucionId)
	);
	
CREATE TABLE Usuario(
	usuarioId INT NOT NULL,
	nombre VARCHAR(20) NOT NULL,
	dni VARCHAR(9) NOT NULL,
	perfilProfesional ENUM('Paleontólogo de campo', 'Preparador paleontólogo', 'Conservador de colecciones', 'Investigador científico', 'Museógrafo', 'Administrador de la base de datos') NOT NULL,
	institucionId INT NOT NULL,
	PRIMARY KEY(usuarioId),
	FOREIGN KEY(institucionId)
		REFERENCES institucion(institucionId),
	UNIQUE(dni)
	);
	
CREATE TABLE Yacimiento(
	yacimientoId INT NOT NULL,
	nombre VARCHAR(20) NOT NULL,
	localizacion VARCHAR(100) NOT NULL,
	descripcion TEXT NOT NULL,
	PRIMARY KEY(yacimientoId)
	);

CREATE TABLE Campana(
	campañaId INT NOT NULL,
	fechaInicio DATE NOT NULL,
	fechaFin DATE,
	objetivos TEXT,
	estadoCampaña ENUM('Activa', 'Finalizada') NOT NULL,
	PRIMARY KEY(campañaId),
	CONSTRAINT fechaCampañaIncorrecta CHECK(fechaInicio < fechaFin AND fechaFin < CURDATE())
	);
	
CREATE TABLE ParticipacionCampana(
	usuarioId INT NOT NULL,
	campañaId INT NOT NULL,
	PRIMARY KEY(usuarioId, campañaId),
	FOREIGN KEY(usuarioId)
		REFERENCES usuario(usuarioId),
	FOREIGN KEY(campañaId)
		REFERENCES campana(campañaId)
	);
	
CREATE TABLE Excavacion(
	excavacionId INT NOT NULL,
	localizacionConcreta VARCHAR(100) NOT NULL,
	fechaIntervencionInicio DATE NOT NULL,
	fechaIntervencionFin DATE,
	campañaId INT NOT NULL,
	PRIMARY KEY(excavacionId),
	FOREIGN KEY(campañaId)
		REFERENCES campana(campañaId)
	CONSTRAINT fechaExcavacionIncorrecta CHECK(fechaIntervencionInicio < fechaIntervencionFin AND fechaIntervencionFin < CURDATE())
	);
	

CREATE TABLE MaterialExcavacion(
	materialId INT NOT NULL,
	descripcion TEXT,
	cantidadDisponible INT,
	excavacionId INT NOT NULL,
	PRIMARY KEY(materialId),
	FOREIGN KEY(excavacionId)
		REFERENCES excavacion(excavacionId),
	CHECK(cantidadDisponible >= 0)
	);
	
CREATE TABLE Hallazgo(
	hallazgoId INT NOT NULL,
	fechaDescubrimiento DATE NOT NULL,
	contextoOriginal TEXT,
	excavacionId INT NOT NULL,
	PRIMARY KEY(hallazgoId),
	FOREIGN KEY(excavacionId)
		REFERENCES excavacion(excavacionId)
	);
	
CREATE TABLE Almacen(
	almacenId INT NOT NULL,
	localizacion VARCHAR(150),
	museoId INT NOT NULL,
	PRIMARY KEY(almacenId),
	FOREIGN KEY(museoId)
		REFERENCES museo(institucionId)
	);

CREATE TABLE RestoOseo(
	restoId INT NOT NULL,
	descripcion TEXT,
	ubicacionActual VARCHAR(150) NOT NULL,
	estadoConservacion TEXT,
	numeroCatalogo INT,
	hallazgoId INT NOT NULL,
	almacenId INT NOT NULL,
	PRIMARY KEY(restoId),
	FOREIGN KEY(hallazgoId)
		REFERENCES Hallazgo(hallazgoId),
	FOREIGN KEY(almacenId)
		REFERENCES Almacen(almacenId),
	UNIQUE(numeroCatalogo)
	);
	
CREATE TABLE ClasificacionTaxonomica(
	taxonomiaId INT NOT NULL,
	nivelTaxonomico VARCHAR(150),
	estadoIdentificacion ENUM('Provisional', 'Confirmada') NOT NULL,
	restoId INT NOT NULL,
	PRIMARY KEY(taxonomiaId),
	FOREIGN KEY(restoId)
		REFERENCES restooseo(restoId)
	);
	
CREATE TABLE Patologia(
	patologiaId INT NOT NULL,
	descripcion TEXT,
	localizacionAtomica VARCHAR(100),
	restoId INT NOT NULL,
	PRIMARY KEY(patologiaId),
	FOREIGN KEY(restoId)
		REFERENCES restooseo(restoId)
	);
	
CREATE TABLE MedicionBiometrica(
	medicionId INT NOT NULL,
	longitud VARCHAR(10),
	altura VARCHAR(10),
	datosMetricos TEXT,
	restoId INT NOT NULL,
	PRIMARY KEY(medicionId),
	FOREIGN KEY(restoId)
		REFERENCES restooseo(restoId),
	CHECK(longitud NOT LIKE '%-%' AND altura NOT LIKE '%-%')
	);
	
CREATE TABLE MovimientoAlmacen(
	movimientoId INT NOT NULL,
	fechaEntrada DATE NOT NULL,
	fechaSalida DATE,
	descripcionMovimiento VARCHAR(150),
	restoId INT NOT NULL,
	almacenId INT NOT NULL,
	PRIMARY KEY(movimientoId),
	FOREIGN KEY(restoId)
		REFERENCES restooseo(restoId),
	FOREIGN KEY(almacenId)
		REFERENCES almacen(almacenId),
	CONSTRAINT fechaMovimientoAlmacenIncorrecta CHECK(fechaEntrada < fechaSalida AND fechaSalida < CURDATE())
	);
	
CREATE TABLE Exposicion(
	exposicionId INT NOT NULL,
	nombre VARCHAR(150) NOT NULL,
	fechaInicio DATE NOT NULL,
	fechafin DATE NOT NULL,
	estadoExposicion ENUM('Planificada', 'Activa', 'Finalizada', 'Suspendida') NOT NULL,
	PRIMARY KEY(exposicionId),
	CONSTRAINT fechaIncorrecta CHECK(fechaInicio < fechaFin)
	);
	
CREATE TABLE Exposicion_RestoOseo(
	exposicionId INT NOT NULL,
	restoId INT NOT NULL,
	PRIMARY KEY(exposicionId, restoId),
	FOREIGN KEY(exposicionId)
		REFERENCES exposicion(exposicionId),
	FOREIGN KEY(restoId)
		REFERENCES restooseo(restoId)
	);

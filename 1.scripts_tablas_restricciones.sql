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

CREATE TABLE Campaña(
	campañaId INT NOT NULL,
	fechaInicio DATE NOT NULL,
	fechaFin DATE,
	objetivos TEXT,
	estadoCampaña ENUM('Activa', 'Finalizada') NOT NULL,
	PRIMARY KEY(campañaId),
	CONSTRAINT fechaIncorrecta CHECK(fechaInicio < fechaFin)
	);
	
CREATE TABLE ParticipacionCampaña(
	usuarioId INT NOT NULL,
	campañaId INT NOT NULL,
	PRIMARY KEY(usuarioId, campañaId),
	FOREIGN KEY(usuarioId)
		REFERENCES usuario(usuarioId),
	FOREIGN KEY(campañaId)
		REFERENCES campaña(campañaId)
	);
	
CREATE TABLE Excavacion(
	excavacionId INT NOT NULL,
	localizacionConcreta VARCHAR(100) NOT NULL,
	fechaIntervencionInicio DATE NOT NULL,
	fechaIntervencionFin DATE,
	campañaId INT NOT NULL,
	PRIMARY KEY(excavacionId),
	FOREIGN KEY(campañaId)
		REFERENCES campaña(campañaId)
	);
	

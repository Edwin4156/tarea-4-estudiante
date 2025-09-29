-- Tablas requeridas por la tarea
CREATE DATABASE IF NOT EXISTS umg_estudiantes CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE umg_estudiantes;

CREATE TABLE IF NOT EXISTS tipos_sangre (
  id_tipo_sangre INT AUTO_INCREMENT PRIMARY KEY,
  sangre VARCHAR(5) NOT NULL
);

CREATE TABLE IF NOT EXISTS estudiantes (
  id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
  carne VARCHAR(4) NOT NULL UNIQUE,
  nombres VARCHAR(100) NOT NULL,
  apellidos VARCHAR(100) NOT NULL,
  direccion VARCHAR(200),
  telefono VARCHAR(20),
  correo_electronico VARCHAR(100),
  id_tipo_sangre INT,
  fecha_nacimiento DATE,
  CONSTRAINT fk_sangre FOREIGN KEY (id_tipo_sangre) REFERENCES tipos_sangre(id_tipo_sangre)
);

INSERT INTO tipos_sangre (sangre) VALUES ('A+'),('A-'),('B+'),('B-'),('AB+'),('AB-'),('O+'),('O-');

INSERT INTO estudiantes (carne,nombres,apellidos,direccion,telefono,correo_electronico,id_tipo_sangre,fecha_nacimiento) VALUES
('E001','Ana','Pérez','Zona 1','5555-1111','ana@example.com',1,'2000-01-15');

// gestion academica universidad

-- TASK 1: Diseño inicial y creación de la base de datos: (DDL)

CREATE DATABASE academico_universidad;

-- TABLA ESTUDIANTES

CREATE TABLE estudiantes (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(255) NOT NULL,
    correo_electronico VARCHAR(255) NOT NULL,
    genero VARCHAR(10),
    identificacion INT  NOT NULL UNIQUE,
    carrera VARCHAR(255),
    fecha_nacimiento DATE,
    fecha_ingreso DATE NOT NULL
);

-- TABLA PROFESORES

CREATE TABLE docentes (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(100) NOT NULL,
    correo_institucional VARCHAR(255) NOT NULL,
    departamento_academico VARCHAR(255),
    anios_experiencia INT CHECK (anios_experiencia >= 0)
);


-- TABLA CURSOS

CREATE TABLE cursos (
    id_curso INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    creditos INT CHECK (creditos > 0),
    semestre INT CHECK (semestre > 0),
    id_docente INT,
    FOREIGN KEY (id_docente) REFERENCES docentes(id_docente)
        ON DELETE SET NULL
);

-- TABLA INSCRIPCIONES

CREATE TABLE inscripciones (
    id_inscripcion INT AUTO_INCREMENT PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_curso INT NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    calificacion_final DECIMAL(4,2),
    FOREIGN KEY (id_estudiante) REFERENCES estudiantes(id_estudiante),
    FOREIGN KEY (id_curso) REFERENCES cursos(id_curso)
);

-- TASK 2: Inserción de datos (DML)

--estudiantes(5)

INSERT INTO estudiantes 
(nombre_completo, correo_electronico, genero, identificacion, carrera, fecha_nacimiento, fecha_ingreso)
VALUES
('Andres David', 'andres@u.edu', 'M', '1001', 'Ingenieria', '2002-05-10', '2022-01-15'),
('Carlos Ruiz', 'carlos@u.edu', 'M', '1002', 'Medicina', '2001-08-20', '2021-01-15'),
('Laura Gomez', 'laura@u.edu', 'F', '1003', 'Derecho', '2000-03-12', '2020-01-15'),
('Juan Perez', 'juan@u.edu', 'M', '1004', 'Ingenieria', '2002-11-01', '2022-01-15'),
('Sofia Diaz', 'sofia@u.edu', 'F', '1005', 'Administracion', '2001-07-07', '2021-01-15');

-- docentes(3)
INSERT INTO docentes
(nombre_completo, correo_institucional, departamento_academico, anios_experiencia)
VALUES
('Dr. Santiago Chaparro', 'santiago@u.edu', 'Ingenieria', 10),
('Dra. Mbappe', 'mbappe@u.edu', 'Ciencias de la Salud', 6),
('Dr. Cristiano Ronaldo', 'cristiano@u.edu', 'Ciencias Sociales', 3);


-- cursos(4)

INSERT INTO cursos (nombre, codigo, creditos, semestre, id_docente)
VALUES
('Bases de Datos', 'BD101', 4, 3, 1),
('Anatomia', 'AN201', 5, 4, 2),
('Derecho Civil', 'DER301', 3, 5, 3),
('Programacion', 'PRO102', 4, 2, 1);

-- inscripciones(10)

INSERT INTO inscripciones
(id_estudiante, id_curso, fecha_inscripcion, calificacion_final)
VALUES
(1,1,'2023-01-10',4.5),
(1,4,'2023-01-10',4.2),
(2,2,'2023-01-11',3.8),
(3,3,'2023-01-12',4.0),
(4,1,'2023-01-13',4.7),
(4,4,'2023-01-13',4.8),
(5,1,'2023-01-14',3.9),
(5,3,'2023-01-14',4.1);


-- 3. Consultas básicas y manipulación:

-- Listar todos los estudiantes con sus inscripciones y cursos (JOIN).

SELECT e.nombre_completo, c.nombre AS curso
FROM estudiantes e
JOIN inscripciones i ON e.id_estudiante = i.id_estudiante
JOIN cursos c ON i.id_curso = c.id_curso;

--Listar cursos dictados por docentes con > 5 años de experiencia.

SELECT c.nombre, d.nombre_completo
FROM cursos c
JOIN docentes d ON c.id_docente = d.id_docente
WHERE d.anios_experiencia > 5;

-- Obtener promedio de calificaciones por curso (GROUP BY + AVG).

SELECT c.nombre, AVG(i.calificacion_final) AS promedio
FROM cursos c
JOIN inscripciones i ON c.id_curso = i.id_curso
GROUP BY c.nombre;
-- Mostrar estudiantes inscritos en más de un curso (HAVING COUNT(*) > 1).

SELECT e.nombre_completo, COUNT(*) AS total_cursos
FROM estudiantes e
JOIN inscripciones i ON e.id_estudiante = i.id_estudiante
GROUP BY e.id_estudiante
HAVING COUNT(*) > 1;

-- ALTER TABLE: agregar columna estado_academico a estudiantes.

ALTER TABLE estudiantes
ADD estado_academico VARCHAR(20) DEFAULT 'Activo';

-- Eliminar un docente y observar el efecto en cursos (revisar ON DELETE en la FK).

DELETE FROM docentes WHERE id_docente = 3;


-- Consultar cursos con más de 2 estudiantes inscritos (GROUP BY + COUNT + HAVING).

SELECT c.nombre, COUNT(i.id_estudiante) AS total_estudiantes
FROM cursos c
JOIN inscripciones i ON c.id_curso = i.id_curso
GROUP BY c.id_curso
HAVING COUNT(i.id_estudiante) > 2;



-- // 4. Subconsultas y funciones:

-- Estudiantes cuya calificación promedio sea > promedio general (AVG() + subconsulta).

SELECT e.nombre_completo
FROM estudiantes e
JOIN inscripciones i ON e.id_estudiante = i.id_estudiante
GROUP BY e.id_estudiante
HAVING AVG(i.calificacion_final) >
      (SELECT AVG(calificacion_final) FROM inscripciones);


-- Nombres de carreras con estudiantes inscritos en cursos del semestre ≥ 2 (IN o EXISTS).

SELECT DISTINCT carrera
FROM estudiantes e
WHERE EXISTS (
    SELECT 1
    FROM inscripciones i
    JOIN cursos c ON i.id_curso = c.id_curso
    WHERE i.id_estudiante = e.id_estudiante
    AND c.semestre = 3
);


-- 5. Creación de una vista:

CREATE VIEW vista_historial_academico AS
SELECT 
    e.nombre_completo AS estudiante,
    c.nombre AS curso,
    d.nombre_completo AS docente,
    c.semestre,
    i.calificacion_final
FROM inscripciones i
JOIN estudiantes e ON i.id_estudiante = e.id_estudiante
JOIN cursos c ON i.id_curso = c.id_curso
JOIN docentes d ON c.id_docente = d.id_docente;


-- 6. Control de acceso y transacciones:

GRANT SELECT ON academico_universidad.vista_historial_academico TO 'revisor'@'localhost';

REVOKE UPDATE ON academico_universidad.inscripciones FROM 'revisor'@'localhost';

-- transacción para actualizar calificación final y luego revertirla usando SAVEPOINT y ROLLBACK.

START TRANSACTION;

SAVEPOINT sp1;

UPDATE inscripciones
SET calificacion_final = 4.9
WHERE id_inscripcion = 1;

ROLLBACK TO sp1;

COMMIT;

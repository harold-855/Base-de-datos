-- tarea 1 Diseño inicial y creacion de bases de datos

CREATE DATABASE IF NOT EXISTS gestion_academica_universidad;
USE gestion_academica_universidad;

CREATE TABLE IF NOT EXISTS estudiantes(
   id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
   nombre_completo VARCHAR(100) NOT NULL,
   correo_electronico VARCHAR(100) NOT NULL UNIQUE,
   genero VARCHAR(20) NOT NULL,
   identificacion VARCHAR(30) NOT NULL UNIQUE,
   carrera VARCHAR(100) NOT NULL,
   fecha_nacimiento DATE NOT NULL,
   fecha_ingreso DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS docentes (
   id_docente INT AUTO_INCREMENT PRIMARY KEY,
   nombre_completo VARCHAR(100) NOT NULL,
   correo_institucional VARCHAR(120) NOT NULL UNIQUE,
   departamento_academico VARCHAR(100) NOT NULL,
   anios_experiencia INT NOT NULL,
   CHECK (anios_experiencia >= 0)
);

CREATE TABLE IF NOT EXISTS cursos (
   id_curso INT AUTO_INCREMENT PRIMARY KEY,
   nombre VARCHAR(100) NOT NULL,
   codigo VARCHAR(20) NOT NULL UNIQUE,
   creditos INT NOT NULL,
   semestre INT NOT NULL,
   id_docente INT NOT NULL,
   CHECK (creditos > 0),
   CHECK (semestre BETWEEN 1 AND 12),
   FOREIGN KEY (id_docente)
       REFERENCES gestion_academica_universidad.docentes(id_docente)
       ON UPDATE CASCADE
       ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS inscripciones (
   id_inscripcion INT AUTO_INCREMENT PRIMARY KEY,
   id_estudiante INT NOT NULL,
   id_curso INT NOT NULL,
   fecha_inscripcion DATE NOT NULL,
   calificacion_final DECIMAL(4,2),
   CHECK (calificacion_final BETWEEN 0 AND 5),
   FOREIGN KEY (id_estudiante)
      REFERENCES gestion_academica_universidad.estudiantes(id_estudiante)
       ON UPDATE CASCADE
       ON DELETE CASCADE,
   FOREIGN KEY (id_curso)
       REFERENCES gestion_academica_universidad.cursos(id_curso)
       ON UPDATE CASCADE
       ON DELETE CASCADE
);

-- tarea 2 insercion de base de datos 	

INSERT IGNORE INTO gestion_academica_universidad.estudiantes
(nombre_completo, correo_electronico, genero, identificacion, carrera, fecha_nacimiento, fecha_ingreso)
VALUES
('Juan Pérez', 'juan.perez@email.com', 'Masculino', '1001', 'Ingeniería de Sistemas', '2002-05-10', '2023-02-01'),
('María Gómez', 'maria.gomez@email.com', 'Femenino', '1002', 'Derecho', '2001-08-15', '2023-02-01'),
('Carlos López', 'carlos.lopez@email.com', 'Masculino', '1003', 'Administración', '2000-11-20', '2022-08-01'),
('Ana Torres', 'ana.torres@email.com', 'Femenino', '1004', 'Ingeniería Industrial', '2003-03-12', '2024-02-01'),
('Luis Martínez', 'luis.martinez@email.com', 'Masculino', '1005', 'Medicina', '1999-07-25', '2021-02-01');

INSERT IGNORE INTO gestion_academica_universidad.docentes
(nombre_completo,correo_institucional,departamento_academico, anios_experiencia)
VALUES
('Carlos Rodríguez', 'carlos.rodriguez@universidad.edu.co', 'Ingeniería de Sistemas', 12),
('María Fernanda Gómez', 'maria.gomez@universidad.edu.co', 'Matemáticas', 8),
('Andrés López', 'andres.lopez@universidad.edu.co', 'Ingeniería Industrial', 15);

INSERT IGNORE INTO gestion_academica_universidad.cursos (nombre,codigo,creditos,semestre, id_docente)
VALUES
('Bases de Datos', 'BD101', 4, 3, 1),
('Programación I', 'PRG101', 5, 1, 1),
('Cálculo Diferencial', 'CAL101', 4, 1, 2),
('Ingeniería de Software', 'IS201', 4, 4, 3);

INSERT IGNORE INTO gestion_academica_universidad.inscripciones ( id_estudiante, id_curso, fecha_inscripcion,calificacion_final)
VALUES
(1, 1, '2026-02-02', 4.5),
(1, 2, '2026-02-02', 4.2),
(2, 2, '2026-02-03', 3.8),
(2, 3, '2026-02-04', 4.0),
(3, 1, '2026-02-05', 3.5),
(4, 4, '2026-02-06', 4.8),
(5, 3, '2026-02-07', 4.1),
(5, 4, '2026-02-08', 3.9);

-- 3 consultas basicas:

-- Listar todos los estudiantes con sus inscripciones y cursos (JOIN).

SELECT
   e.id_estudiante,
   e.nombre_completo,
   c.nombre AS curso,
   i.fecha_inscripcion,
   i.calificacion_final
FROM gestion_academica_universidad.estudiantes e
INNER JOIN gestion_academica_universidad.inscripciones i
   ON e.id_estudiante = i.id_estudiante
INNER JOIN gestion_academica_universidad.cursos c
   ON i.id_curso = c.id_curso;

-- Listar cursos dictados por docentes con > 5 años de experiencia.

SELECT
   c.nombre AS curso,
   d.nombre_completo AS docente,
   d.anios_experiencia
FROM gestion_academica_universidad.cursos c
INNER JOIN gestion_academica_universidad.docentes d
   ON c.id_docente = d.id_docente
WHERE d.anios_experiencia > 5;

-- Obtener promedio de calificaciones por curso (GROUP BY + AVG).

SELECT
   c.nombre AS curso,
   AVG(i.calificacion_final) AS promedio_calificaciones
FROM gestion_academica_universidad.cursos c
INNER JOIN gestion_academica_universidad.inscripciones i
   ON c.id_curso = i.id_curso
GROUP BY c.id_curso, c.nombre;

-- Mostrar estudiantes inscritos en más de un curso (HAVING COUNT(*) > 1).

SELECT
   e.id_estudiante,
   e.nombre_completo,
   COUNT(i.id_curso) AS cantidad_cursos
FROM gestion_academica_universidad.estudiantes e
INNER JOIN gestion_academica_universidad.inscripciones i
   ON e.id_estudiante = i.id_estudiante
GROUP BY e.id_estudiante, e.nombre_completo
HAVING COUNT(i.id_curso) > 1;

-- ALTER TABLE: agregar columna estado_academico a estudiantes.

ALTER TABLE gestion_academica_universidad.estudiantes
ADD estado_academico VARCHAR(20) NOT NULL DEFAULT 'Activo';

-- Eliminar un docente y observar el efecto en cursos (revisar ON DELETE en la FK).

SELECT * FROM gestion_academica_universidad.docentes;

DELETE FROM gestion_academica_universidad.docentes
WHERE id_docente = 1;

-- "Al intentar eliminar un docente que tiene cursos asociados, MySQL rechazó la operación debido a la restricción ON DELETE RESTRICT, preservando la integridad referencial de la base de datos.


-- Consultar cursos con más de 2 estudiantes inscritos (GROUP BY + COUNT + HAVING).

SELECT
   c.nombre,
   COUNT(i.id_estudiante) AS total_estudiantes
FROM gestion_academica_universidad.cursos c
INNER JOIN gestion_academica_universidad.inscripciones i
   ON c.id_curso = i.id_curso
GROUP BY c.id_curso, c.nombre
HAVING COUNT(i.id_estudiante) > 2;

-- tarea 4 subconsultas y funciones 

-- Estudiantes cuya calificación promedio sea > promedio general (AVG() + subconsulta)

SELECT
   e.id_estudiante,
   e.nombre_completo,
   ROUND(AVG(i.calificacion_final),2) AS promedio_estudiante
FROM gestion_academica_universidad.estudiantes e
INNER JOIN gestion_academica_universidad.inscripciones i
   ON e.id_estudiante = i.id_estudiante
GROUP BY e.id_estudiante, e.nombre_completo
HAVING AVG(i.calificacion_final) >
(
   SELECT AVG(calificacion_final)
   FROM gestion_academica_universidad.inscripciones
);

-- Nombres de carreras con estudiantes inscritos en cursos del semestre ≥ 2 (IN o EXISTS)."

SELECT DISTINCT
    e.carrera
FROM gestion_academica_universidad.estudiantes e
WHERE e.id_estudiante IN (
    SELECT i.id_estudiante
    FROM gestion_academica_universidad.inscripciones i
    INNER JOIN gestion_academica_universidad.cursos c
        ON i.id_curso = c.id_curso
    WHERE c.semestre >= 2
);

-- Usar ROUND, SUM, MAX, MIN, COUNT para obtener indicadores.

SELECT
    ROUND(AVG(calificacion_final), 2) AS promedio_general,
    SUM(calificacion_final) AS suma_calificaciones,
    MAX(calificacion_final) AS nota_maxima,
    MIN(calificacion_final) AS nota_minima,
    COUNT(*) AS total_inscripciones
FROM gestion_academica_universidad.inscripciones;

-- 5. Creación de una vista:

CREATE OR REPLACE VIEW gestion_academica_universidad.vista_historial_academico AS
SELECT
   e.nombre_completo AS estudiante,
   c.nombre AS curso,
   d.nombre_completo AS docente,
   c.semestre,
   i.calificacion_final
FROM gestion_academica_universidad.estudiantes e
INNER JOIN gestion_academica_universidad.inscripciones i
   ON e.id_estudiante = i.id_estudiante
INNER JOIN gestion_academica_universidad.cursos c
   ON i.id_curso = c.id_curso
INNER JOIN gestion_academica_universidad.docentes d
   ON c.id_docente = d.id_docente;

--  tarea 6. Control de acceso y transacciones:

-- Otorga permisos de solo lectura a un rol revisor_academico sobre la vista (GRANT SELECT).


-- Crear rol
CREATE ROLE revisor_academico;

-- Dar permiso de solo lectura
GRANT SELECT
ON gestion_academica_universidad.vista_historial_academico
TO revisor_academico;

-- Revocar permisos de modificación
REVOKE INSERT, UPDATE, DELETE
ON gestion_academica_universidad.inscripciones
FROM revisor_academico;

-- Iniciar transacción
START TRANSACTION;

-- Actualizar una calificación
UPDATE gestion_academica_universidad.inscripciones
SET calificacion_final = 5.0
WHERE id_inscripcion = 1;

-- Crear punto de restauración
SAVEPOINT cambio_calificacion;

-- Segunda actualización
UPDATE gestion_academica_universidad.inscripciones
SET calificacion_final = 2.0
WHERE id_inscripcion = 2;

-- Deshacer el segundo cambio
ROLLBACK TO SAVEPOINT cambio_calificacion;

-- Confirmar los cambios restantes
COMMIT;


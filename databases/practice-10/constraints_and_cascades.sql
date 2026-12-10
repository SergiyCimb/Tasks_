-- Практична робота №10. Обмеження цілісності, RESTRICT, CASCADE та NULL з UNIQUE

CREATE SCHEMA IF NOT EXISTS college;

DROP TABLE IF EXISTS college.course_materials CASCADE;
DROP TABLE IF EXISTS college.enrollments CASCADE;
DROP TABLE IF EXISTS college.courses CASCADE;
DROP TABLE IF EXISTS college.departments CASCADE;

CREATE TABLE college.departments (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY,
    code VARCHAR(10) NOT NULL,
    name TEXT NOT NULL,
    CONSTRAINT pk_departments PRIMARY KEY (department_id),
    CONSTRAINT uq_departments_code UNIQUE (code)
);

CREATE TABLE college.courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY,
    department_id INTEGER NOT NULL,
    code VARCHAR(16) NOT NULL,
    title VARCHAR(150) NOT NULL,
    credits SMALLINT NOT NULL DEFAULT 3,
    tuition_fee NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    syllabus_url VARCHAR(255) UNIQUE,
    CONSTRAINT pk_courses PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_code UNIQUE (code),
    CONSTRAINT fk_courses_department FOREIGN KEY (department_id)
        REFERENCES college.departments (department_id)
        ON DELETE RESTRICT,
    CONSTRAINT chk_courses_credits CHECK (credits BETWEEN 1 AND 30),
    CONSTRAINT chk_courses_tuition_fee CHECK (tuition_fee >= 0)
);

CREATE TABLE college.course_materials (
    material_id INTEGER GENERATED ALWAYS AS IDENTITY,
    course_id INTEGER NOT NULL,
    title VARCHAR(150) NOT NULL,
    CONSTRAINT pk_course_materials PRIMARY KEY (material_id),
    CONSTRAINT fk_materials_course FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id)
        ON DELETE CASCADE
);

INSERT INTO college.departments (code, name) VALUES
    ('IT', 'Інформаційні технології'),
    ('FIZ', 'Фізика');

INSERT INTO college.courses (department_id, code, title, credits, tuition_fee, syllabus_url) VALUES
    (1, 'DB', 'Бази даних', 4, 12000.00, NULL),
    (1, 'WEB', 'Вебтехнології', 3, 10500.00, NULL),
    (2, 'PHYS1', 'Загальна фізика', 5, 9000.00, 'https://example.edu/phys1');

INSERT INTO college.course_materials (course_id, title) VALUES
    (1, 'Конспект з реляційної моделі'),
    (1, 'Лабораторний практикум SQL'),
    (2, 'Основи HTML та CSS');

-- Демонстрація ON DELETE CASCADE:
SELECT * FROM college.course_materials WHERE course_id = 1;
DELETE FROM college.courses WHERE course_id = 1;
SELECT * FROM college.course_materials WHERE course_id = 1;

-- Практична робота №14. Операції JOIN (INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL JOIN, USING vs ON)

-- 1. Підготовка структури та тестових даних для демонстрації всіх JOIN
CREATE SCHEMA IF NOT EXISTS college;

DROP TABLE IF EXISTS college.enrollments CASCADE;
DROP TABLE IF EXISTS college.students CASCADE;
DROP TABLE IF EXISTS college.courses CASCADE;
DROP TABLE IF EXISTS college.departments CASCADE;

CREATE TABLE college.departments (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(10) NOT NULL UNIQUE,
    name TEXT NOT NULL
);

CREATE TABLE college.courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_id INTEGER REFERENCES college.departments(department_id) ON DELETE SET NULL,
    code VARCHAR(16) NOT NULL UNIQUE,
    title VARCHAR(150) NOT NULL,
    credits SMALLINT NOT NULL DEFAULT 3,
    tuition_fee NUMERIC(10, 2) NOT NULL DEFAULT 0.00
);

CREATE TABLE college.students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    group_code VARCHAR(20) NOT NULL
);

CREATE TABLE college.enrollments (
    enrollment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id INTEGER REFERENCES college.students(student_id) ON DELETE SET NULL,
    course_id INTEGER REFERENCES college.courses(course_id) ON DELETE CASCADE,
    grade SMALLINT
);

INSERT INTO college.departments (department_id, code, name) OVERRIDING SYSTEM VALUE VALUES
    (1, 'IT', 'Інформаційні технології'),
    (2, 'FIZ', 'Фізика'),
    (3, 'MATH', 'Математика'); -- підрозділ без курсів

INSERT INTO college.courses (course_id, department_id, code, title, credits, tuition_fee) OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 'DB', 'Бази даних', 4, 12000.00),
    (2, 1, 'WEB', 'Вебтехнології', 3, 10500.00),
    (3, 2, 'PHYS1', 'Загальна фізика', 5, 9500.00),
    (4, NULL, 'OPT1', 'Вступ до ШІ (без підрозділу)', 4, 11000.00); -- курс без підрозділу (department_id IS NULL)

INSERT INTO college.students (student_id, full_name, group_code) OVERRIDING SYSTEM VALUE VALUES
    (101, 'Іваненко Олена', '42-ІПЗ'),
    (102, 'Коваленко Максим', '42-ІПЗ'),
    (103, 'Ткаченко Анна', '42-ІПЗ');

INSERT INTO college.enrollments (student_id, course_id, grade) VALUES
    (101, 1, 92),
    (102, 1, 84),
    (103, 2, 79),
    (NULL, 1, 88); -- реєстрація без студента (student_id IS NULL)

-- 2. INNER JOIN із USING (зникають рядки без пари: курс OPT1 без підрозділу та підрозділ MATH без курсів)
SELECT d.name AS department, c.title AS course
FROM college.courses AS c
JOIN college.departments AS d USING (department_id)
ORDER BY d.name;

-- 3. LEFT JOIN від departments до courses (зберігаються підрозділи без курсів, наприклад 'Математика', з course = NULL)
SELECT d.name AS department, c.title AS course
FROM college.departments AS d
LEFT JOIN college.courses AS c USING (department_id)
ORDER BY d.name, c.title;

-- 4. RIGHT JOIN від departments до courses (додаються курси без підрозділу, наприклад 'Вступ до ШІ (без підрозділу)', з department = NULL)
SELECT d.name AS department, c.title AS course
FROM college.departments AS d
RIGHT JOIN college.courses AS c USING (department_id)
ORDER BY d.name NULLS LAST, c.title;

-- 5. FULL JOIN від departments до courses (об'єднує обидва зовнішні боки: і підрозділи без курсів, і курси без підрозділу)
SELECT d.name AS department, c.title AS course
FROM college.departments AS d
FULL JOIN college.courses AS c USING (department_id)
ORDER BY d.name NULLS LAST, c.title NULLS LAST;

-- 6. Звіт «студент — курс — оцінка» із використанням двох JOIN
SELECT
    s.full_name AS student_name,
    c.title AS course_title,
    e.grade AS grade
FROM college.enrollments AS e
LEFT JOIN college.students AS s ON s.student_id = e.student_id
LEFT JOIN college.courses AS c ON c.course_id = e.course_id
ORDER BY student_name NULLS LAST, course_title;

-- 7. Різниця між USING та ON на прикладі та вплив на стовпці результату
-- При USING (department_id) спільний стовпець department_id об'єднується в один стовпець без дубля і без кваліфікації d./c.
SELECT department_id, d.name AS department, c.title AS course
FROM college.departments AS d
JOIN college.courses AS c USING (department_id);

-- При ON d.department_id = c.department_id обидва стовпці залишаються окремими у вихідному наборі (потрібно вказувати d.department_id або c.department_id).
SELECT d.department_id AS dept_id_from_d, c.department_id AS dept_id_from_c, d.name AS department, c.title AS course
FROM college.departments AS d
JOIN college.courses AS c ON d.department_id = c.department_id;

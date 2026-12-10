-- Практична робота №9. Команди DML (INSERT, UPDATE, DELETE, SELECT)

INSERT INTO college.departments (code, name) VALUES
    ('IT', 'Інформаційні технології'),
    ('FIZ', 'Фізика');

INSERT INTO college.courses (department_id, code, title, credits, tuition_fee) VALUES
    (1, 'DB', 'Бази даних', 4, 12000.00),
    (1, 'WEB', 'Вебтехнології', 3, 10500.00);

INSERT INTO college.students (student_id, full_name, group_code) VALUES
    (101, 'Іваненко Олена', '42-ІПЗ'),
    (102, 'Коваленко Максим', '42-ІПЗ'),
    (103, 'Ткаченко Анна', '42-ІПЗ');

INSERT INTO college.enrollments (student_id, course_id, enrolled_on, status, grade)
VALUES (101, 1, '2026-09-01', 'active', 92)
RETURNING student_id, course_id, enrolled_on, status, grade;

INSERT INTO college.enrollments (student_id, course_id, enrolled_on, status, grade) VALUES
    (102, 1, '2026-09-01', 'active', 84),
    (103, 1, '2026-09-02', 'active', 78),
    (101, 2, '2026-09-02', 'active', 88);

SELECT student_id, course_id, status, grade
FROM college.enrollments
WHERE course_id = 1 AND student_id = 101;

UPDATE college.enrollments
SET status = 'completed'
WHERE course_id = 1 AND student_id = 101;

SELECT student_id, course_id, status, grade
FROM college.enrollments
WHERE course_id = 1 AND student_id = 101;

SELECT * FROM college.enrollments ORDER BY student_id, course_id;

DELETE FROM college.enrollments
WHERE course_id = 2 AND student_id = 101;

SELECT * FROM college.enrollments ORDER BY student_id, course_id;

SELECT code AS course_code, title AS course_title, credits, tuition_fee,
       ROUND(tuition_fee / credits, 2) AS fee_per_credit
FROM college.courses
ORDER BY fee_per_credit DESC;

SELECT student_id, course_id, status AS enrollment_status, grade AS score_100,
       ROUND(COALESCE(grade, 0) / 20.0, 1) AS approx_score_5
FROM college.enrollments
ORDER BY grade DESC NULLS LAST;

SELECT department_id AS dept_id, code AS dept_code, name AS department_name
FROM college.departments
ORDER BY department_name ASC;

SELECT student_id, course_id, enrolled_on,
       ('2026-12-10'::date - enrolled_on) AS days_enrolled
FROM college.enrollments
ORDER BY days_enrolled DESC;

SELECT student_id AS sid, course_id AS cid, grade AS final_grade,
       (grade + 5) AS bonus_preview
FROM college.enrollments
WHERE grade >= 80
ORDER BY final_grade DESC;

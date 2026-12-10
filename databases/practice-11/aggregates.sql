-- Практична робота №11. Агрегація, GROUP BY, HAVING та операції над множинами

SELECT d.department_id, d.code, d.name, COUNT(c.course_id) AS courses_count
FROM college.departments d
LEFT JOIN college.courses c ON c.department_id = d.department_id
GROUP BY d.department_id, d.code, d.name
ORDER BY d.department_id;

SELECT ROUND(AVG(credits), 2) AS avg_credits
FROM college.courses;

SELECT MIN(grade) AS min_grade, MAX(grade) AS max_grade
FROM college.enrollments
WHERE grade IS NOT NULL;

SELECT course_id, COUNT(*) AS enrollments
FROM college.enrollments
GROUP BY course_id
HAVING COUNT(*) >= 2;

SELECT course_id, COUNT(*) AS high_grade_enrollments
FROM college.enrollments
WHERE grade >= 80
GROUP BY course_id;

SELECT code FROM college.courses WHERE department_id = 1
UNION
SELECT code FROM college.courses WHERE department_id = 2;

SELECT code FROM college.courses WHERE department_id = 1
UNION ALL
SELECT code FROM college.courses WHERE department_id = 2;

SELECT code FROM college.courses WHERE department_id = 1
INTERSECT
SELECT code FROM college.courses WHERE department_id = 2;

SELECT code FROM college.courses WHERE department_id = 1
EXCEPT
SELECT code FROM college.courses WHERE department_id = 2;

SELECT c.course_id, c.code AS course_code, c.title AS course_title,
       COUNT(e.student_id) AS students_count
FROM college.courses c
LEFT JOIN college.enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.code, c.title
ORDER BY students_count DESC, c.course_id ASC;

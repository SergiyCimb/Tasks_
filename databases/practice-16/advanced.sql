-- Практична робота №16. Наскрізний набір запитів для схеми college

-- 1. Звіт «Підрозділ -> кількість курсів -> кількість реєстрацій» з двома JOIN та агрегацією
SELECT
    d.name AS department,
    COUNT(DISTINCT c.course_id) AS courses,
    COUNT(e.enrollment_id) AS enrollments
FROM college.departments AS d
LEFT JOIN college.courses AS c USING (department_id)
LEFT JOIN college.enrollments AS e USING (course_id)
GROUP BY d.name
ORDER BY enrollments DESC, d.name ASC;

-- 2. «Середній бал студента» з JOIN, агрегацією та фільтрацією HAVING (лише студенти з >= 1 оцінкою)
SELECT
    s.student_id,
    s.full_name AS student_name,
    COUNT(e.grade) AS graded_courses,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM college.students AS s
JOIN college.enrollments AS e ON e.student_id = s.student_id
WHERE e.grade IS NOT NULL
GROUP BY s.student_id, s.full_name
HAVING COUNT(e.grade) >= 1
ORDER BY avg_grade DESC, s.student_id ASC;

-- 3. «Курси, які жодного разу не обрали»
-- 3a. Через LEFT JOIN і перевірку NULL
SELECT c.course_id, c.code, c.title
FROM college.courses AS c
LEFT JOIN college.enrollments AS e ON e.course_id = c.course_id
WHERE e.course_id IS NULL
ORDER BY c.course_id;

-- 3b. Той самий результат через NOT EXISTS
SELECT c.course_id, c.code, c.title
FROM college.courses AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM college.enrollments AS e
    WHERE e.course_id = c.course_id
)
ORDER BY c.course_id;

-- 4. «Викладачі, які ведуть найбільше курсів» — з підзапитом у FROM (або HAVING)
SELECT
    t.teacher_id,
    t.full_name AS teacher_name,
    tc.courses_count
FROM (
    SELECT
        c.teacher_id,
        COUNT(*) AS courses_count
    FROM college.courses AS c
    WHERE c.teacher_id IS NOT NULL
    GROUP BY c.teacher_id
) AS tc
JOIN college.teachers AS t ON t.teacher_id = tc.teacher_id
WHERE tc.courses_count = (
    SELECT MAX(cnt)
    FROM (
        SELECT COUNT(*) AS cnt
        FROM college.courses
        WHERE teacher_id IS NOT NULL
        GROUP BY teacher_id
    ) AS max_sub
)
ORDER BY t.teacher_id;

-- 5. Комбінований звіт: студенти, що мають оцінку вищу за середню по курсу, — з корельованим підзапитом
SELECT
    s.student_id,
    s.full_name AS student_name,
    c.course_id,
    c.title AS course_title,
    e.grade AS student_grade,
    ROUND((
        SELECT AVG(e2.grade)
        FROM college.enrollments AS e2
        WHERE e2.course_id = e.course_id
          AND e2.grade IS NOT NULL
    ), 2) AS course_avg_grade
FROM college.enrollments AS e
JOIN college.students AS s ON s.student_id = e.student_id
JOIN college.courses AS c ON c.course_id = e.course_id
WHERE e.grade IS NOT NULL
  AND e.grade > (
      SELECT AVG(e2.grade)
      FROM college.enrollments AS e2
      WHERE e2.course_id = e.course_id
        AND e2.grade IS NOT NULL
  )
ORDER BY c.course_id, e.grade DESC;

-- 6. Операція над множинами: коди курсів, які є і в першого, і в другого підрозділу, через INTERSECT
SELECT code FROM college.courses WHERE department_id = 1
INTERSECT
SELECT code FROM college.courses WHERE department_id = 2;

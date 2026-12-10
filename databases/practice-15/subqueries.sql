-- Практична робота №15. Підзапити (скалярні, багаторядкові, корельовані, у FROM, порівняння з JOIN)

-- 1. Скалярний підзапит: курси, дорожчі за середню плату
SELECT title, tuition_fee
FROM college.courses
WHERE tuition_fee > (SELECT AVG(tuition_fee) FROM college.courses)
ORDER BY tuition_fee DESC;

-- 2. Багаторядковий підзапит з IN: студенти, які мають реєстрацію на курси з кредитами > 4
SELECT s.student_id, s.full_name, s.group_code
FROM college.students AS s
WHERE s.student_id IN (
    SELECT DISTINCT e.student_id
    FROM college.enrollments AS e
    WHERE e.student_id IS NOT NULL
      AND e.course_id IN (
          SELECT c.course_id
          FROM college.courses AS c
          WHERE c.credits > 4
      )
)
ORDER BY s.student_id;

-- 3. Багаторядкові підзапити з ANY та ALL (кредити курсів порівняно з курсами підрозділу фізики 'FIZ')
-- 3a. Більше за будь-який (> ANY) курс підрозділу фізики
SELECT course_id, code, title, credits
FROM college.courses
WHERE credits > ANY (
    SELECT c2.credits
    FROM college.courses AS c2
    JOIN college.departments AS d2 ON d2.department_id = c2.department_id
    WHERE d2.code = 'FIZ'
)
ORDER BY credits DESC, course_id;

-- 3b. Більше за всі (> ALL) курси підрозділу фізики
SELECT course_id, code, title, credits
FROM college.courses
WHERE credits > ALL (
    SELECT c2.credits
    FROM college.courses AS c2
    JOIN college.departments AS d2 ON d2.department_id = c2.department_id
    WHERE d2.code = 'FIZ'
)
ORDER BY credits DESC, course_id;

-- 4. Корельований підзапит з EXISTS: підрозділи, що мають хоча б один курс із реєстраціями
SELECT d.department_id, d.code, d.name
FROM college.departments AS d
WHERE EXISTS (
    SELECT 1
    FROM college.courses AS c
    JOIN college.enrollments AS e ON e.course_id = c.course_id
    WHERE c.department_id = d.department_id
)
ORDER BY d.department_id;

-- 5. Розв'язання одного завдання двома способами: підзапит vs JOIN
-- Завдання: знайти унікальні назви курсів, на які є хоча б одна реєстрація.

-- Спосіб А (підзапит з IN):
SELECT DISTINCT c.course_id, c.title
FROM college.courses AS c
WHERE c.course_id IN (
    SELECT DISTINCT e.course_id FROM college.enrollments AS e
)
ORDER BY c.course_id;

-- Спосіб Б (INNER JOIN + DISTINCT):
SELECT DISTINCT c.course_id, c.title
FROM college.courses AS c
INNER JOIN college.enrollments AS e ON e.course_id = c.course_id
ORDER BY c.course_id;

-- 6. Підзапит у секції FROM як похідна таблиця: групування реєстрацій за курсами всередині та підсумовування ззовні
SELECT
    COUNT(*) AS courses_with_enrollments,
    SUM(per_course.enrollments_cnt) AS total_enrollments,
    ROUND(AVG(per_course.enrollments_cnt), 2) AS avg_enrollments_per_course
FROM (
    SELECT
        e.course_id,
        COUNT(*) AS enrollments_cnt
    FROM college.enrollments AS e
    GROUP BY e.course_id
) AS per_course;

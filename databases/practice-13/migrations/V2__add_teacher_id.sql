-- Міграція V2: додавання обов'язкового стовпця teacher_id до college.courses із зовнішнім ключем
-- Враховуємо наявні дані: спочатку додаємо стовпець як nullable із DEFAULT, наповнюємо/задаємо викладача за замовчуванням,
-- додаємо FOREIGN KEY і встановлюємо NOT NULL.

INSERT INTO college.teachers (full_name, email)
SELECT 'Непризначений викладач', 'unassigned.teacher@college.local'
WHERE NOT EXISTS (
    SELECT 1 FROM college.teachers WHERE email = 'unassigned.teacher@college.local'
);

ALTER TABLE college.courses
    ADD COLUMN teacher_id INTEGER;

UPDATE college.courses
SET teacher_id = (
    SELECT teacher_id FROM college.teachers WHERE email = 'unassigned.teacher@college.local' LIMIT 1
)
WHERE teacher_id IS NULL;

ALTER TABLE college.courses
    ALTER COLUMN teacher_id SET DEFAULT 1,
    ALTER COLUMN teacher_id SET NOT NULL,
    ADD CONSTRAINT fk_courses_teacher FOREIGN KEY (teacher_id)
        REFERENCES college.teachers (teacher_id)
        ON DELETE RESTRICT;

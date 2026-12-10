-- Практична робота №8. Демонстрація ALTER TABLE, TRUNCATE, DROP та помилки зовнішнього ключа

ALTER TABLE college.courses ADD COLUMN description TEXT;
ALTER TABLE college.courses ALTER COLUMN description SET DEFAULT 'опис відсутній';
ALTER TABLE college.courses DROP COLUMN description;

CREATE TEMP TABLE tmp_sample (
    id INTEGER PRIMARY KEY,
    title TEXT NOT NULL
);

INSERT INTO tmp_sample (id, title) VALUES (1, 'Перший рядок'), (2, 'Другий рядок');
SELECT COUNT(*) AS rows_before_truncate FROM tmp_sample;

TRUNCATE TABLE tmp_sample;
SELECT COUNT(*) AS rows_after_truncate FROM tmp_sample;
INSERT INTO tmp_sample (id, title) VALUES (3, 'Рядок після TRUNCATE');
SELECT * FROM tmp_sample;

DROP TABLE tmp_sample;

-- Спроба видалити батьківську таблицю, на яку посилається зовнішній ключ:
-- DROP TABLE college.departments;
-- ERROR: cannot drop table college.departments because other objects depend on it
-- DETAIL: constraint fk_courses_department on table college.courses depends on table college.departments
-- HINT: Use DROP ... CASCADE to drop the dependent objects too.

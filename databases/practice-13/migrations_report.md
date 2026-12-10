# Практична робота №13. Міграції схеми бази даних (стиль Flyway: `V1`, `V2`, `V3`)

Файли міграцій розташовані у каталозі [`migrations/`](migrations/):
* [`migrations/V1__init.sql`](migrations/V1__init.sql) — початковий стан схеми `college` з усіма таблицями практичної №8 (та довідником `teachers` для зв'язку з курсами).
* [`migrations/V2__add_teacher_id.sql`](migrations/V2__add_teacher_id.sql) — додавання обов'язкового стовпця `teacher_id` до `college.courses` із зовнішнім ключем `fk_courses_teacher` на `college.teachers(teacher_id)` та безпечною підготовкою наявних рядків.
* [`migrations/V3__drop_status.sql`](migrations/V3__drop_status.sql) — видалення стовпця `status` із `college.enrollments`.

## 1. Журнал застосування міграцій на чистій базі

| Версія | Файл | Результат застосування | Зміни у схемі `college` |
| :--- | :--- | :--- | :--- |
| `V1` | `V1__init.sql` | `APPLIED` (успішно) | Створено схему `college` та таблиці `departments`, `teachers`, `courses`, `students`, `enrollments`, `lessons`, `journal_entries` із ключами й обмеженнями. |
| `V2` | `V2__add_teacher_id.sql` | `APPLIED` (успішно) | Додано стовпець `teacher_id` у `college.courses`, заповнено значення за замовчуванням для наявних рядків, задано `DEFAULT`, `NOT NULL` і зовнішній ключ `fk_courses_teacher`. |
| `V3` | `V3__drop_status.sql` | `APPLIED` (успішно) | Видалено стовпець `status` із `college.enrollments`. |

## 2. Розпізнавання повторного застосування міграції (ідемпотентність / журнал версій)
Інструмент міграцій (наприклад, Flyway або таблиця обліку `schema_migrations(version, applied_at, checksum)`) перед виконанням файлу перевіряє, чи версія `V1`, `V2`, `V3` уже записана як успішно застосована у таблиці історії міграцій:
* якщо версія вже присутня у журналі — виконання скрипта **пропускається** (`SKIPPED` / уже застосована), щоб не повторювати DDL-зміни й не отримати помилок повторного створення об'єктів;
* додатково можна контролювати `IF NOT EXISTS` / `IF EXISTS` та контрольну суму (`checksum`) файлу міграції.

## 3. Зворотні кроки (`rollback` / down-міграції) для кожної міграції
* **Відкат `V3` (повернення `status` у `college.enrollments`):**
  ```sql
  ALTER TABLE college.enrollments
      ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'active';
  ```
* **Відкат `V2` (зняття обмеження, `NOT NULL`, `DEFAULT` та видалення `teacher_id` з `college.courses`):**
  ```sql
  ALTER TABLE college.courses
      DROP CONSTRAINT IF EXISTS fk_courses_teacher,
      ALTER COLUMN teacher_id DROP NOT NULL,
      ALTER COLUMN teacher_id DROP DEFAULT,
      DROP COLUMN IF EXISTS teacher_id;
  ```
* **Відкат `V1` (видалення таблиць початкової схеми в залежному порядку):**
  ```sql
  DROP TABLE IF EXISTS college.journal_entries, college.lessons, college.enrollments,
      college.students, college.courses, college.teachers, college.departments CASCADE;
  ```

## 4. Сценарій зміни, яку неможливо безпечно виконати як одну атомарну «наївну» міграцію, та розбиття на кроки
* **Проблемний сценарій:** переведення стовпця `college.courses.code` на обов'язкове унікальне значення (`NOT NULL` + `UNIQUE`) у форматі верхнього регістру без пробілів у таблиці, де вже є рядки з `NULL`, дублікатами або значеннями на кшталт `' db '` чи `'web'`. Одна «наївна» міграція `ALTER TABLE ... ALTER COLUMN code SET NOT NULL; ALTER TABLE ... ADD CONSTRAINT ... UNIQUE (code);` впаде на перших же «брудних» даних.
* **Розбиття на безпечні кроки:**
  1. **Крок 1 (очищення та нормалізація даних):** нормалізувати значення (`TRIM(UPPER(code))`), заповнити відсутні коди тимчасовими/коректними значеннями та усунути або узгодити дублікати.
  2. **Крок 2 (валідація без блокування старих записів):** додати `CHECK` у режимі `NOT VALID`, перевірити існуючі рядки та виконати `VALIDATE CONSTRAINT`.
  3. **Крок 3 (фіксація жорстких обмежень):** встановити `SET NOT NULL` і додати обмеження `UNIQUE (code)`.

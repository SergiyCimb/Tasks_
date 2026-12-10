# Практична робота №10. Обмеження цілісності, `RESTRICT`, `CASCADE` та `NULL`

SQL-скрипт наведено у [`constraints_and_cascades.sql`](constraints_and_cascades.sql).

* **Обмеження та порушення:** `PRIMARY KEY` і `UNIQUE` відхиляють дублікати (`duplicate key value violates ... constraint`), `FOREIGN KEY` блокує неіснуюче батьківське посилання (`violates foreign key constraint`), `NOT NULL` забороняє `NULL` в обов'язковому полі (`violates not-null constraint`), `CHECK` відхиляє значення поза діапазоном (`violates check constraint`), а `DEFAULT` підставляє значення при `INSERT`, якщо поле пропущено або задано `DEFAULT`.
* **`ON DELETE RESTRICT` vs `ON DELETE CASCADE`:** `RESTRICT` забороняє видалення підрозділу, на який посилаються курси (`fk_courses_department`); `CASCADE` автоматично видаляє дочірні матеріали курсу при видаленні самого курсу (`fk_materials_course`).
* **`UNIQUE` та `NULL`:** у PostgreSQL стандартне обмеження `UNIQUE` допускає кілька рядків із `NULL`, оскільки `NULL` не вважаються рівними одне одному.

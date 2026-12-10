# Практична робота №8. Зміна структури таблиць (`ALTER`, `TRUNCATE`, `DROP`) та залежності зовнішніх ключів

Повний виконуваний DDL-скрипт наведено у [`schema.sql`](schema.sql), демонстрацію змін структури, `TRUNCATE` та `DROP` — у [`alter.sql`](alter.sql).

* **`ALTER TABLE`:** додавання стовпця `description`, встановлення `DEFAULT 'опис відсутній'` та подальше видалення `DROP COLUMN description`.
* **`TRUNCATE` vs `DROP`:** `TRUNCATE` очищає всі рядки, але залишає таблицю та її структуру; `DROP` повністю видаляє таблицю та її метадані.
* **Помилка зовнішнього ключа:** при спробі видалити таблицю `college.departments`, на яку посилається `fk_courses_department` із `college.courses`, PostgreSQL повертає `ERROR: cannot drop table college.departments because other objects depend on it`.
* **Небезпечні зміни структури:** `DROP COLUMN` і `DROP TABLE` видаляють дані/об'єкти безповоротно, звуження типу в `ALTER COLUMN ... TYPE` може призвести до втрати точності/помилок, додавання `NOT NULL` або `CHECK` може не пройти на наявних некоректних рядках, а `DROP ... CASCADE` зачіпає залежні об'єкти.

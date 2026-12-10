-- Міграція V3: видалення непотрібного стовпця status із таблиці college.enrollments
ALTER TABLE college.enrollments
    DROP COLUMN IF EXISTS status;

CREATE SCHEMA IF NOT EXISTS college;

DROP TABLE IF EXISTS college.enrollments CASCADE;
DROP TABLE IF EXISTS college.courses CASCADE;
DROP TABLE IF EXISTS college.departments CASCADE;

CREATE TABLE college.departments (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY,
    code VARCHAR(10) NOT NULL,
    name TEXT NOT NULL,
    CONSTRAINT pk_departments PRIMARY KEY (department_id),
    CONSTRAINT uq_departments_code UNIQUE (code)
);

CREATE TABLE college.courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY,
    department_id INTEGER NOT NULL,
    code VARCHAR(16) NOT NULL,
    title VARCHAR(150) NOT NULL,
    credits SMALLINT NOT NULL,
    tuition_fee NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_courses PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_code UNIQUE (code),
    CONSTRAINT fk_courses_department FOREIGN KEY (department_id)
        REFERENCES college.departments (department_id)
        ON DELETE RESTRICT,
    CONSTRAINT chk_courses_credits CHECK (credits BETWEEN 1 AND 30),
    CONSTRAINT chk_courses_tuition_fee CHECK (tuition_fee >= 0)
);

CREATE TABLE college.enrollments (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    grade SMALLINT,
    CONSTRAINT pk_enrollments PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_enrollments_course FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id)
        ON DELETE RESTRICT,
    CONSTRAINT chk_enrollments_grade CHECK (grade IS NULL OR (grade BETWEEN 0 AND 100))
);

CREATE TABLE IF NOT EXISTS college.students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY,
    full_name VARCHAR(120) NOT NULL,
    group_code VARCHAR(20) NOT NULL,
    CONSTRAINT pk_students PRIMARY KEY (student_id)
);

CREATE TABLE IF NOT EXISTS college.lessons (
    lesson_id INTEGER GENERATED ALWAYS AS IDENTITY,
    course_id INTEGER NOT NULL,
    lesson_date DATE NOT NULL DEFAULT CURRENT_DATE,
    topic VARCHAR(200) NOT NULL,
    CONSTRAINT pk_lessons PRIMARY KEY (lesson_id),
    CONSTRAINT fk_lessons_course FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id)
        ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS college.journal_entries (
    entry_id INTEGER GENERATED ALWAYS AS IDENTITY,
    student_id INTEGER NOT NULL,
    lesson_id INTEGER NOT NULL,
    grade SMALLINT,
    CONSTRAINT pk_journal_entries PRIMARY KEY (entry_id),
    CONSTRAINT uq_journal_student_lesson UNIQUE (student_id, lesson_id),
    CONSTRAINT fk_journal_student FOREIGN KEY (student_id)
        REFERENCES college.students (student_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_journal_lesson FOREIGN KEY (lesson_id)
        REFERENCES college.lessons (lesson_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_journal_grade CHECK (grade IS NULL OR (grade BETWEEN 0 AND 100))
);

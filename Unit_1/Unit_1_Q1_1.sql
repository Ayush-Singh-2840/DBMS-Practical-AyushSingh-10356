-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 1
-- Question Number: 1.1
-- Practical Title: University Database Blueprint

-- Database users and responsibilities:
-- Administrator: maintains accounts, backups, permissions and database performance;
--   requires all schema metadata, user privileges and operational logs.
-- Faculty: views assigned courses and enrolled students; records grades.
-- Student: views own profile, course registrations and published grades.
-- Examination Cell: views student/course enrollment and verifies and publishes results.
--
-- Three-schema architecture:
-- EXTERNAL: [Student view] [Faculty view] [Exam-cell view] [Administrator view]
--                            |
--                            v
-- CONCEPTUAL: Department --< Student; Department --< Course
--                 Student --< Enrollment >-- Course
--                            |
--                            v
-- INTERNAL: tables, data pages, indexes, files and storage structures
--
-- Logical independence: adding a student's phone column does not change a view
-- that explicitly selects student_id, name and department_id.
-- Physical independence: adding an index to enrollment does not change tables,
-- views or SQL queries used by applications.
CREATE SCHEMA q11;
SET search_path TO q11;
CREATE TABLE department(
    department_id INT PRIMARY KEY,
    department_name VARCHAR(60) UNIQUE NOT NULL
);
CREATE TABLE student(
    student_id INT PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    department_id INT NOT NULL REFERENCES department(department_id)
);
CREATE TABLE course(
    course_id INT PRIMARY KEY,
    title VARCHAR(80) NOT NULL,
    department_id INT NOT NULL REFERENCES department(department_id)
);
CREATE TABLE enrollment(
    student_id INT REFERENCES student(student_id),
    course_id INT REFERENCES course(course_id),
    grade CHAR(1) CHECK (grade IN ('A','B','C','D','F')),
    PRIMARY KEY(student_id,course_id)
);
INSERT INTO department VALUES (1,'CSE'),(2,'Management');
INSERT INTO student VALUES (101,'Aman',1),(102,'Riya',1),(103,'Neha',2);
INSERT INTO course VALUES (201,'DBMS',1),(202,'Programming',1),(203,'Marketing',2);
INSERT INTO enrollment VALUES (101,201,'A'),(102,201,'B'),(103,203,'A');
CREATE VIEW student_results AS
SELECT s.student_id,s.name,c.title,e.grade
FROM student s JOIN enrollment e USING(student_id) JOIN course c USING(course_id);
SELECT * FROM student_results ORDER BY student_id,title;
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
CREATE INDEX idx_enrollment_course ON enrollment(course_id);
-- Same external view after logical and physical changes:
SELECT * FROM student_results ORDER BY student_id,title;

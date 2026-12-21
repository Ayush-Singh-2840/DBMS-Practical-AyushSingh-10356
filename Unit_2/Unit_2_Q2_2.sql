-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints

-- Candidate keys: Student(student_id), Student(email); Subject(subject_id),
-- Subject(subject_code); Exam(exam_id), Exam(subject_id, exam_date);
-- Question(question_id), Question(exam_id, question_no);
-- Student_Response(student_id, question_id).
-- Primary keys chosen below; foreign keys express references between relations.
-- Super key example: (student_id, name) uniquely identifies a student, but is not minimal.
-- Domain integrity: marks > 0, response option A-D, NOT NULL values.
-- Entity integrity: a PK must be unique and non-null.
-- Referential integrity: FK must match the parent table's key.
CREATE SCHEMA q22;
SET search_path TO q22;
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL);
CREATE TABLE subject(subject_id INT PRIMARY KEY, subject_code VARCHAR(12) UNIQUE NOT NULL,
    title VARCHAR(80) NOT NULL);
CREATE TABLE exam(exam_id INT PRIMARY KEY, subject_id INT NOT NULL REFERENCES subject,
    exam_date DATE NOT NULL, UNIQUE(subject_id,exam_date));
CREATE TABLE question(question_id INT PRIMARY KEY, exam_id INT NOT NULL REFERENCES exam,
    question_no INT CHECK(question_no>0) NOT NULL, question_text TEXT NOT NULL,
    marks INT CHECK(marks>0) NOT NULL, correct_option CHAR(1) CHECK(correct_option IN ('A','B','C','D')) NOT NULL,
    UNIQUE(exam_id,question_no));
CREATE TABLE student_response(student_id INT REFERENCES student,
    question_id INT REFERENCES question, selected_option CHAR(1) CHECK(selected_option IN ('A','B','C','D')) NOT NULL,
    PRIMARY KEY(student_id,question_id));
INSERT INTO student VALUES (1,'Aman','aman@example.com'),(2,'Riya','riya@example.com');
INSERT INTO subject VALUES (1,'CS301','DBMS');
INSERT INTO exam VALUES (101,1,'2026-12-15');
INSERT INTO question VALUES (11,101,1,'Which key uniquely identifies a row?',2,'A'),
 (12,101,2,'Which command retrieves rows?',2,'B');
INSERT INTO student_response VALUES (1,11,'A'),(1,12,'B'),(2,11,'C'),(2,12,'B');
-- Controlled invalid cases: caught so execution continues.
DO $$
BEGIN
    BEGIN
        INSERT INTO student VALUES (1,'Duplicate','other@example.com');
        RAISE EXCEPTION 'Duplicate ID was not rejected';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'Rejected duplicate student ID (entity integrity).';
    END;
    BEGIN
        INSERT INTO student_response VALUES (999,11,'A');
        RAISE EXCEPTION 'Invalid foreign key was not rejected';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'Rejected nonexistent student (referential integrity).';
    END;
    BEGIN
        UPDATE student_response SET selected_option='Z' WHERE student_id=1 AND question_id=11;
        RAISE EXCEPTION 'Invalid option was not rejected';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'Rejected option Z (domain integrity).';
    END;
END $$;
SELECT s.name,SUM(CASE WHEN r.selected_option=q.correct_option THEN q.marks ELSE 0 END) AS score
FROM student_response r JOIN student s USING(student_id) JOIN question q USING(question_id)
GROUP BY s.student_id,s.name ORDER BY s.student_id;

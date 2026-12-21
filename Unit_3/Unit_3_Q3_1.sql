-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 3
-- Question Number: 3.1
-- Practical Title: Academic Records: DDL, DML & Constraints

CREATE SCHEMA q31;
SET search_path TO q31;
CREATE TABLE department(dept_id INT PRIMARY KEY, dept_name VARCHAR(60) UNIQUE NOT NULL);
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(70) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL, age INT CHECK(age>=16) NOT NULL,
    dept_id INT NOT NULL REFERENCES department);
CREATE TABLE faculty(faculty_id INT PRIMARY KEY, name VARCHAR(70) NOT NULL,
    dept_id INT NOT NULL REFERENCES department);
CREATE TABLE course(course_id INT PRIMARY KEY, title VARCHAR(80) NOT NULL,
    credits INT CHECK(credits BETWEEN 1 AND 6) NOT NULL,
    dept_id INT NOT NULL REFERENCES department, faculty_id INT NOT NULL REFERENCES faculty);
CREATE TABLE enrollment(student_id INT REFERENCES student, course_id INT REFERENCES course,
    grade CHAR(1) CHECK(grade IN ('A','B','C','D','F')), PRIMARY KEY(student_id,course_id));
INSERT INTO department VALUES (1,'CSE'),(2,'ECE'),(3,'ME');
INSERT INTO student VALUES
 (1,'Aman','a@example.com',19,1),(2,'Riya','r@example.com',20,1),
 (3,'Neha','n@example.com',19,1),(4,'Kabir','k@example.com',20,2),
 (5,'Isha','i@example.com',19,2),(6,'Arjun','ar@example.com',21,3),
 (7,'Sana','s@example.com',20,3),(8,'Dev','d@example.com',19,1),
 (9,'Temporary','temp@example.com',20,1);
INSERT INTO faculty VALUES (11,'Dr. Rao',1),(12,'Dr. Das',1),
 (13,'Dr. Mehta',2),(14,'Dr. Sen',3);
INSERT INTO course VALUES (101,'DBMS',4,1,11),(102,'DSA',4,1,12),
 (103,'Python',3,1,12),(104,'Circuits',4,2,13),(105,'Signals',3,2,13),
 (106,'Mechanics',4,3,14);
INSERT INTO enrollment VALUES (1,101,'A'),(1,102,'B'),(2,101,'B'),
 (2,103,'A'),(3,102,'A'),(4,104,'B'),(4,105,'A'),(5,104,'A'),
 (5,105,'B'),(6,106,'A'),(7,106,'B'),(8,103,'A');
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
ALTER TABLE student ALTER COLUMN name TYPE VARCHAR(100);
UPDATE student SET phone='9000000010' WHERE student_id=1;
UPDATE enrollment SET grade='A' WHERE student_id=1 AND course_id=102;
-- A safe conditional delete of a temporary un-enrolled record.
DELETE FROM student s WHERE s.student_id=9 AND NOT EXISTS
 (SELECT 1 FROM enrollment e WHERE e.student_id=s.student_id);
-- Demonstrate DROP on a disposable table without removing academic data.
CREATE TABLE scratch_demo(id INT);
DROP TABLE scratch_demo;
DO $$
BEGIN
 BEGIN
  INSERT INTO student(student_id,name,email,age,dept_id) VALUES(10,'Invalid','x@example.com',12,1);
  RAISE EXCEPTION 'Age check failed to reject input';
 EXCEPTION WHEN check_violation THEN RAISE NOTICE 'Invalid age rejected by CHECK.';
 END;
 BEGIN
  INSERT INTO enrollment VALUES(999,101,'A');
  RAISE EXCEPTION 'Foreign key failed to reject input';
 EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'Unknown student rejected by FOREIGN KEY.';
 END;
 BEGIN
  INSERT INTO student(student_id,name,email,age,dept_id) VALUES(10,'Duplicate','a@example.com',19,1);
  RAISE EXCEPTION 'Unique check failed to reject input';
 EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'Duplicate email rejected by UNIQUE.';
 END;
END $$;
SELECT 'Department' AS table_name,COUNT(*) AS records FROM department
UNION ALL SELECT 'Student',COUNT(*) FROM student
UNION ALL SELECT 'Faculty',COUNT(*) FROM faculty
UNION ALL SELECT 'Course',COUNT(*) FROM course
UNION ALL SELECT 'Enrollment',COUNT(*) FROM enrollment;
SELECT s.student_id,s.name,d.dept_name,s.phone FROM student s
JOIN department d USING(dept_id) ORDER BY s.student_id;
SELECT * FROM enrollment ORDER BY student_id,course_id;

-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 2
-- Question Number: 2.3
-- Practical Title: Relational Algebra Query Workbench

CREATE SCHEMA q23;
SET search_path TO q23;
CREATE TABLE department(dept_id INT PRIMARY KEY,dept_name VARCHAR(60) UNIQUE NOT NULL);
CREATE TABLE student(student_id INT PRIMARY KEY,name VARCHAR(60) NOT NULL,
    dept_id INT REFERENCES department);
CREATE TABLE course(course_id INT PRIMARY KEY,title VARCHAR(60) NOT NULL,
    dept_id INT REFERENCES department);
CREATE TABLE enrollment(student_id INT REFERENCES student,course_id INT REFERENCES course,
    grade CHAR(1),PRIMARY KEY(student_id,course_id));
INSERT INTO department VALUES (1,'CSE'),(2,'ECE');
INSERT INTO student VALUES (1,'Aman',1),(2,'Riya',1),(3,'Neha',2),(4,'Kabir',1);
INSERT INTO course VALUES (10,'DBMS',1),(11,'DSA',1),(12,'Circuits',2),(13,'Signals',2);
INSERT INTO enrollment VALUES (1,10,'A'),(1,11,'B'),(2,10,'A'),(3,12,'B'),(4,11,'A');
-- Notation: sigma = selection; pi = projection; join = natural join;
-- minus = set difference; union = set union; divide = relational division.
-- 1. Students of CSE:
-- pi(Student_ID,Name)(STUDENT join sigma(Dept_Name='CSE')(DEPARTMENT))
-- Intermediate: selected department.
SELECT * FROM department WHERE dept_name='CSE';
SELECT student_id,name FROM student JOIN department USING(dept_id)
WHERE dept_name='CSE' ORDER BY student_id;
-- 2. Students enrolled in DBMS (Course_ID=10):
-- pi(Student_ID,Name)(STUDENT join sigma(Course_ID=10)(ENROLLMENT))
-- Intermediate: enrollment rows for course 10.
SELECT * FROM enrollment WHERE course_id=10 ORDER BY student_id;
SELECT s.student_id,s.name FROM student s JOIN enrollment e USING(student_id)
WHERE e.course_id=10 ORDER BY s.student_id;
-- 3. Courses with no enrollments:
-- COURSE join (pi(Course_ID)(COURSE) minus pi(Course_ID)(ENROLLMENT))
-- Intermediate: IDs with enrollments.
SELECT DISTINCT course_id FROM enrollment ORDER BY course_id;
SELECT course_id,title FROM course WHERE course_id IN
 (SELECT course_id FROM course EXCEPT SELECT course_id FROM enrollment) ORDER BY course_id;
-- 4. Students enrolled in EVERY CSE course:
-- STUDENT join (pi(Student_ID,Course_ID)(ENROLLMENT)
-- divide pi(Course_ID)(sigma(Dept_ID=1)(COURSE)))
-- Intermediate: divisor.
SELECT course_id FROM course WHERE dept_id=1 ORDER BY course_id;
SELECT s.student_id,s.name FROM student s WHERE NOT EXISTS (
 SELECT 1 FROM course c WHERE c.dept_id=1 AND NOT EXISTS (
 SELECT 1 FROM enrollment e WHERE e.student_id=s.student_id AND e.course_id=c.course_id))
ORDER BY s.student_id;
-- 5. Students enrolled in either DBMS or DSA:
-- STUDENT join (pi(Student_ID)(sigma(Course_ID=10)(ENROLLMENT))
-- union pi(Student_ID)(sigma(Course_ID=11)(ENROLLMENT)))
SELECT student_id,name FROM student WHERE student_id IN (
 SELECT student_id FROM enrollment WHERE course_id=10
 UNION
 SELECT student_id FROM enrollment WHERE course_id=11) ORDER BY student_id;

-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 4
-- Question Number: 4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer

-- UNIVERSITY_RECORD(SID, SName, DID, DName, CID, CName, FID, FName, Grade)
-- Assumptions: each student has one department; each course has one instructor;
-- one grade per student/course.
-- Functional dependencies:
-- SID -> SName, DID
-- DID -> DName
-- CID -> CName, FID
-- FID -> FName
-- (SID,CID) -> Grade
-- Attribute closures:
-- SID+ = {SID,SName,DID,DName} (cannot determine CID)
-- CID+ = {CID,CName,FID,FName} (cannot determine SID)
-- DID+ = {DID,DName}; FID+ = {FID,FName}
-- (SID,CID)+ = {SID,CID,SName,DID,DName,CName,FID,FName,Grade}
-- SID and CID are absent from all right-hand sides, so every superkey must
-- contain both. Together they determine all attributes; neither alone does.
-- Candidate key and selected primary key: (SID,CID).
-- Superkey example: (SID,CID,Grade), not minimal.
-- Partial dependencies: SID -> SName,DID and CID -> CName,FID.
-- Transitive dependencies: SID -> DID -> DName; CID -> FID -> FName.
-- SQL evidence: small consistent instance and a table listing calculated closures.
CREATE SCHEMA q41;
SET search_path TO q41;
CREATE TABLE university_record(
 student_id INT,student_name VARCHAR(60),dept_id INT,dept_name VARCHAR(60),
 course_id INT,course_name VARCHAR(60),faculty_id INT,faculty_name VARCHAR(60),grade CHAR(1),
 PRIMARY KEY(student_id,course_id));
INSERT INTO university_record VALUES
 (1,'Aman',10,'CSE',101,'DBMS',201,'Dr. Rao','A'),
 (1,'Aman',10,'CSE',102,'DSA',202,'Dr. Das','B'),
 (2,'Riya',10,'CSE',101,'DBMS',201,'Dr. Rao','A'),
 (3,'Neha',20,'ECE',103,'Circuits',203,'Dr. Sen','B');
SELECT * FROM university_record ORDER BY student_id,course_id;
-- A dependency violation query returns zero rows for consistent data.
SELECT student_id FROM university_record GROUP BY student_id
HAVING COUNT(DISTINCT (student_name,dept_id))>1;
SELECT course_id FROM university_record GROUP BY course_id
HAVING COUNT(DISTINCT (course_name,faculty_id))>1;
SELECT dept_id FROM university_record GROUP BY dept_id HAVING COUNT(DISTINCT dept_name)>1;
SELECT faculty_id FROM university_record GROUP BY faculty_id HAVING COUNT(DISTINCT faculty_name)>1;
SELECT * FROM (VALUES
 ('SID','SID,SName,DID,DName',FALSE),
 ('CID','CID,CName,FID,FName',FALSE),
 ('DID','DID,DName',FALSE),
 ('FID','FID,FName',FALSE),
 ('SID,CID','SID,CID,SName,DID,DName,CName,FID,FName,Grade',TRUE)
) AS closure_calculations(attributes,attribute_closure,is_candidate_key);

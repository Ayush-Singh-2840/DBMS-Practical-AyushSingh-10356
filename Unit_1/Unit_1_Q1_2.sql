-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic

-- Data dictionary (PK = primary key, FK = foreign key):
-- Patient: patient_id INT PK, name VARCHAR(80), dob DATE, phone VARCHAR(15)
-- Doctor: doctor_id INT PK, name VARCHAR(80), specialty VARCHAR(60)
-- Appointment: appointment_id INT PK, patient_id INT FK, doctor_id INT FK,
--              visit_at TIMESTAMP, status VARCHAR(15)
-- Prescription: prescription_id INT PK, appointment_id INT FK,
--               medicine VARCHAR(100), dosage VARCHAR(50)
-- Billing: bill_id INT PK, appointment_id INT FK UNIQUE, amount NUMERIC(10,2),
--          paid BOOLEAN
-- Schema = permanent design (tables, columns, types and constraints).
-- Instance = data stored at a particular time (sample rows inserted below).
-- Patient/Doctor each have one-to-many appointments; one appointment may
-- have many prescriptions and at most one bill.
-- A DBMS reduces duplication using keys, maintains consistency via constraints,
-- supports simultaneous access using transactions/locking and enables recovery
-- through logs and backups, unlike independent files.
CREATE SCHEMA q12;
SET search_path TO q12;
CREATE TABLE patient(patient_id INT PRIMARY KEY, name VARCHAR(80) NOT NULL,
    dob DATE NOT NULL, phone VARCHAR(15));
CREATE TABLE doctor(doctor_id INT PRIMARY KEY, name VARCHAR(80) NOT NULL,
    specialty VARCHAR(60) NOT NULL);
CREATE TABLE appointment(appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES patient, doctor_id INT NOT NULL REFERENCES doctor,
    visit_at TIMESTAMP NOT NULL,
    status VARCHAR(15) CHECK(status IN ('Booked','Completed','Cancelled')) NOT NULL,
    UNIQUE(doctor_id,visit_at));
CREATE TABLE prescription(prescription_id INT PRIMARY KEY,
    appointment_id INT NOT NULL REFERENCES appointment,
    medicine VARCHAR(100) NOT NULL, dosage VARCHAR(50) NOT NULL);
CREATE TABLE billing(bill_id INT PRIMARY KEY,
    appointment_id INT UNIQUE NOT NULL REFERENCES appointment,
    amount NUMERIC(10,2) CHECK(amount>=0) NOT NULL, paid BOOLEAN NOT NULL DEFAULT FALSE);
INSERT INTO patient VALUES (1,'Aarav','2003-02-10','9000000001'),(2,'Isha','2002-05-21','9000000002');
INSERT INTO doctor VALUES (1,'Dr. Sharma','General Medicine'),(2,'Dr. Rao','Dermatology');
INSERT INTO appointment VALUES (101,1,1,'2026-12-10 10:00','Completed'),
 (102,2,2,'2026-12-10 11:00','Completed');
INSERT INTO prescription VALUES (1,101,'Medicine A','As prescribed'),(2,102,'Medicine B','As prescribed');
INSERT INTO billing VALUES (1,101,500,TRUE),(2,102,700,FALSE);
SELECT a.appointment_id,p.name AS patient,d.name AS doctor,a.visit_at,a.status,b.amount,b.paid
FROM appointment a JOIN patient p USING(patient_id) JOIN doctor d USING(doctor_id)
JOIN billing b USING(appointment_id) ORDER BY a.appointment_id;
SELECT * FROM prescription ORDER BY prescription_id;

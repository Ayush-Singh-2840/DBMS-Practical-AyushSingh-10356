-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 5
-- Question Number: 5.1
-- Practical Title: PL/pgSQL Stored Procedure & Function Toolkit

CREATE SCHEMA q51;
SET search_path TO q51;
CREATE TABLE employee(employee_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL,
 department VARCHAR(30) NOT NULL,basic_pay NUMERIC(12,2) NOT NULL CHECK(basic_pay>=0),
 allowances NUMERIC(12,2) NOT NULL CHECK(allowances>=0),
 deductions NUMERIC(12,2) NOT NULL CHECK(deductions>=0));
CREATE TABLE salary_transaction(transaction_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 employee_id INT NOT NULL REFERENCES employee,pay_month DATE NOT NULL,
 net_salary NUMERIC(12,2) NOT NULL CHECK(net_salary>=0),UNIQUE(employee_id,pay_month));
INSERT INTO employee VALUES (1,'Aman','IT',30000,5000,2000),
 (2,'Riya','IT',40000,6000,3000),(3,'Neha','HR',28000,4000,1500);
CREATE FUNCTION calculate_net_salary(p_basic NUMERIC,p_allowance NUMERIC,p_deduction NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
BEGIN
 IF p_basic IS NULL OR p_allowance IS NULL OR p_deduction IS NULL
    OR p_basic<0 OR p_allowance<0 OR p_deduction<0
    OR p_deduction>p_basic+p_allowance THEN
  RAISE EXCEPTION 'Invalid salary components' USING ERRCODE='22023';
 ELSE
  RETURN p_basic+p_allowance-p_deduction;
 END IF;
END $$;
-- Explicit cursor and loop, with variables and parameter passing.
CREATE PROCEDURE process_payroll(p_department VARCHAR,p_month DATE)
LANGUAGE plpgsql AS $$
DECLARE
 emp RECORD;
 net NUMERIC;
 processed INT:=0;
 staff CURSOR FOR SELECT * FROM employee WHERE department=p_department ORDER BY employee_id;
BEGIN
 IF p_month IS NULL OR EXTRACT(DAY FROM p_month)<>1 THEN
  RAISE EXCEPTION 'Provide the first date of a month' USING ERRCODE='22023';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM employee WHERE department=p_department) THEN
  RAISE EXCEPTION 'Unknown department' USING ERRCODE='22023';
 END IF;
 OPEN staff;
 LOOP
  FETCH staff INTO emp;
  EXIT WHEN NOT FOUND;
  net:=calculate_net_salary(emp.basic_pay,emp.allowances,emp.deductions);
  IF EXISTS(SELECT 1 FROM salary_transaction WHERE employee_id=emp.employee_id AND pay_month=p_month) THEN
   RAISE NOTICE 'Payroll already processed for employee %',emp.employee_id;
  ELSE
   INSERT INTO salary_transaction(employee_id,pay_month,net_salary)
    VALUES(emp.employee_id,p_month,net);
   processed:=processed+1;
  END IF;
 END LOOP;
 CLOSE staff;
 RAISE NOTICE 'Payroll processed for % employee(s)',processed;
END $$;
SELECT calculate_net_salary(30000,5000,2000) AS calculated_net_salary;
CALL process_payroll('IT','2026-12-01');
CALL process_payroll('HR','2026-12-01');
CALL process_payroll('IT','2026-12-01');
-- Invalid input tests with exception handling.
DO $$
BEGIN
 BEGIN
  PERFORM calculate_net_salary(30000,5000,-1);
  RAISE EXCEPTION 'Invalid salary was accepted';
 EXCEPTION WHEN invalid_parameter_value THEN RAISE NOTICE 'Rejected negative deduction.';
 END;
 BEGIN
  CALL process_payroll('Unknown','2026-12-01');
  RAISE EXCEPTION 'Unknown department was accepted';
 EXCEPTION WHEN invalid_parameter_value THEN RAISE NOTICE 'Rejected unknown department.';
 END;
 BEGIN
  CALL process_payroll('IT','2026-12-15');
  RAISE EXCEPTION 'Invalid month was accepted';
 EXCEPTION WHEN invalid_parameter_value THEN RAISE NOTICE 'Rejected non-first-day pay month.';
 END;
END $$;
SELECT t.transaction_id,e.name,e.department,t.pay_month,t.net_salary
FROM salary_transaction t JOIN employee e USING(employee_id) ORDER BY t.transaction_id;

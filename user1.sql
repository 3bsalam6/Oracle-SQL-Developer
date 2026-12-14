CREATE TABLE department (
  dept_id    NUMBER        PRIMARY KEY,
  dept_name  VARCHAR2(50)  NOT NULL
);

CREATE TABLE employees (
  emp_id    NUMBER         PRIMARY KEY,
  name      VARCHAR2(100)  NOT NULL,
  salary    NUMBER(10,2)   NOT NULL,
  dept_id   NUMBER         NOT NULL,
  CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);

INSERT INTO department VALUES (1, 'HR');
INSERT INTO department VALUES (2, 'IT');
INSERT INTO department VALUES (3, 'Finance');
COMMIT;

Select * From department;    


CREATE OR REPLACE FUNCTION raise_salary (p_dept_id Integer) RETURN Integer as
  v_rows NUMBER;
BEGIN
  UPDATE employees
     SET salary = salary * 1.10
   WHERE dept_id = p_dept_id;

  v_rows := SQL%ROWCOUNT;
  RETURN v_rows;              
END raise_salary;
/

GRANT SELECT, INSERT, UPDATE ON employees  TO user2;
GRANT SELECT ON department TO user2;
GRANT EXECUTE ON raise_salary TO user2;

SET SERVEROUTPUT ON;
DECLARE
  v_n NUMBER;
BEGIN
  v_n := raise_salary(1);
  DBMS_OUTPUT.PUT_LINE('USER1 raised salary for ' || v_n || ' employees (NOT committed)');
END;
/

ROLLBACK;


UPDATE employees SET salary = salary + 100 WHERE emp_id = 1;

UPDATE employees SET salary = salary + 100 WHERE emp_id = 2;

ROLLBACK;


CREATE OR REPLACE FUNCTION avg_salary (p_dept_id NUMBER) RETURN NUMBER IS
  v_avg NUMBER;
BEGIN
  SELECT AVG(salary) INTO v_avg FROM employees WHERE dept_id = p_dept_id;
  RETURN v_avg;
END;
/

SELECT avg_salary(1) FROM dual;

CREATE OR REPLACE PROCEDURE total_salary (p_dept_id NUMBER) IS
  v_total NUMBER;
BEGIN
  SELECT SUM(salary) INTO v_total FROM employees WHERE dept_id = p_dept_id;
  DBMS_OUTPUT.PUT_LINE('Total salary = ' || v_total);
END;
/

EXEC total_salary(1);

CREATE TABLE salary_audit (
  emp_id      NUMBER,
  old_salary  NUMBER,
  new_salary  NUMBER,
  change_date DATE
);

CREATE OR REPLACE TRIGGER trg_salary_changes
AFTER UPDATE OF salary ON employees
FOR EACH ROW
BEGIN
  INSERT INTO salary_audit VALUES (:OLD.emp_id, :OLD.salary, :NEW.salary, SYSDATE);
END;
/

UPDATE employees SET salary = salary + 500 WHERE emp_id = 3;

COMMIT;

SELECT * FROM salary_audit;
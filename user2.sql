INSERT INTO user1.employees (emp_id, name, salary, dept_id) VALUES (1, 'Ahmed',  5000, 1);
INSERT INTO user1.employees (emp_id, name, salary, dept_id) VALUES (2, 'Sara',   6000, 1);
INSERT INTO user1.employees (emp_id, name, salary, dept_id) VALUES (3, 'Omar',   8000, 2);
INSERT INTO user1.employees (emp_id, name, salary, dept_id) VALUES (4, 'Mona',   9000, 2);
INSERT INTO user1.employees (emp_id, name, salary, dept_id) VALUES (5, 'Khaled', 7000, 3);
COMMIT;

SELECT * FROM user1.employees;

SET SERVEROUTPUT ON;
DECLARE
  v_n Integer;
BEGIN
  v_n := user1.raise_salary(1);      
  DBMS_OUTPUT.PUT_LINE('USER2 raised salary for ' || v_n || ' employees');
END;
/


UPDATE user1.employees SET salary = salary + 100 WHERE emp_id = 2;

UPDATE user1.employees SET salary = salary + 100 WHERE emp_id = 1;

ROLLBACK;
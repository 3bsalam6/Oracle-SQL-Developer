# Oracle SQL Developer — Database Administration, Concurrency & PL/SQL Project

A hands-on Oracle Database project designed for **Oracle SQL Developer** that demonstrates user and privilege delegation, multi-session concurrency control (row-level locking, blocking session monitoring, and deadlocks), and PL/SQL programming (functions, procedures, and audit triggers).

## Repository Structure

| File | SQL Developer Connection | Purpose |
| :--- | :--- | :--- |
| [`Sys_con.sql`](Sys_con.sql) | `SYS` (as `SYSDBA`) | Creates the `user_creator_role` role and `manager` user with delegated admin privileges; provides `v$session` queries to monitor blocking sessions. |
| [`manager_con.sql`](manager_con.sql) | `manager` | Creates `user1` (schema owner) and `user2` (limited user) and assigns system privileges. |
| [`user1.sql`](user1.sql) | `user1` | Defines tables, grants object privileges to `user2`, runs locking/deadlock scenarios, and implements PL/SQL functions, procedures, and an audit trigger. |
| [`user2.sql`](user2.sql) | `user2` | Inserts employee records into `user1.employees` and executes concurrent transactions to demonstrate row locking and deadlocks. |

## Key Concepts Demonstrated

- **User & Privilege Management (RBAC):** Custom role creation (`user_creator_role`), privilege delegation via `WITH ADMIN OPTION`, and least-privilege access (`user2` receives only `CREATE SESSION` plus explicit object privileges from `user1`).
- **Concurrency & Locking:** Uncommitted updates holding row-level locks across sessions, live lock/blocker inspection using `v$session`, and reproducing an Oracle deadlock (`ORA-00060`).
- **PL/SQL Development:**
  - Stored functions (`raise_salary`, `avg_salary`)
  - Stored procedures (`total_salary` with `DBMS_OUTPUT`)
  - Row-level `AFTER UPDATE` trigger (`trg_salary_changes`) writing to an audit table (`salary_audit`)

## Prerequisites

- **Oracle Database** (e.g., Oracle Database XE / 19c / 21c / 23ai)
- **Oracle SQL Developer**

> **Multitenant (CDB/PDB) Note:** On Oracle 12c and later, connect to a Pluggable Database (such as `XEPDB1` or `ORCLPDB`) so local usernames (`manager`, `user1`, `user2`) do not require a `C##` prefix.

### SQL Developer Connections

Set up four connections in Oracle SQL Developer (create the `manager`, `user1`, and `user2` connections after their respective `CREATE USER` statements are executed):

| Connection Name | Username | Password | Role |
| :--- | :--- | :--- | :--- |
| `Sys_con` | `SYS` | *(your SYS password)* | `SYSDBA` |
| `manager_con` | `manager` | `123` | Default |
| `user1` | `user1` | `123` | Default |
| `user2` | `user2` | `123` | Default |

## Step-by-Step Execution Guide

Because this project demonstrates multi-session concurrency, run the statements **step-by-step** (`Ctrl+Enter` in SQL Developer) across open worksheets rather than executing each file all at once.

### 1. Administrative Setup & User Creation
1. Open **`Sys_con.sql`** (as `SYS as SYSDBA`) and run lines 1–16 to create `user_creator_role`, create `manager`, and grant privileges `WITH ADMIN OPTION`.
2. Open **`manager_con.sql`** (as `manager`) and run the entire script to create `user1` and `user2` and grant their system privileges.

### 2. Schema Creation, Grants & Seed Data
1. In **`user1.sql`** (as `user1`), run lines 1–36 to:
   - Create the `department` and `employees` tables.
   - Seed departments (`1: HR`, `2: IT`, `3: Finance`) and commit.
   - Create the `raise_salary` function.
   - Grant `SELECT`, `INSERT`, `UPDATE` on `employees`, `SELECT` on `department`, and `EXECUTE` on `raise_salary` to `user2`.
2. In **`user2.sql`** (as `user2`), run lines 1–8 to insert 5 sample employees into `user1.employees`, commit, and verify the data.

### 3. Row-Level Locking & Blocking Session Monitoring
1. In **`user1.sql`**, run lines 38–45 (`raise_salary(1)`) **without committing**. This locks all rows in department `1`.
2. In **`user2.sql`**, run lines 10–17 (`user1.raise_salary(1)`). This session will hang, waiting on `user1`'s lock.
3. In **`Sys_con.sql`**, run lines 19–34 to query `v$session` and inspect the blocking session (`USER1`), waiting session (`USER2`), wait event, and wait duration.
4. In **`user1.sql`**, run `ROLLBACK;` (line 47) to release the lock. `user2`'s statement will immediately resume and complete (commit or rollback `user2` before proceeding).

### 4. Deadlock Simulation
1. In **`user1.sql`**, run line 50 (`UPDATE employees ... WHERE emp_id = 1;`).
2. In **`user2.sql`**, run line 20 (`UPDATE user1.employees ... WHERE emp_id = 2;`).
3. In **`user1.sql`**, run line 52 (`UPDATE employees ... WHERE emp_id = 2;`) — `user1` waits for `user2`.
4. In **`user2.sql`**, run line 22 (`UPDATE user1.employees ... WHERE emp_id = 1;`) — creates a circular wait. Oracle automatically detects the deadlock and raises `ORA-00060: deadlock detected while waiting for resource` in one of the sessions.
5. Run `ROLLBACK;` in both `user1.sql` (line 54) and `user2.sql` (line 24) to clean up.

### 5. PL/SQL Functions, Procedures & Audit Trigger
In **`user1.sql`**, run lines 57–96 to:
- Create and test `avg_salary(p_dept_id)` (`SELECT avg_salary(1) FROM dual;`).
- Create and test `total_salary(p_dept_id)` (`EXEC total_salary(1);`).
- Create the `salary_audit` table and `trg_salary_changes` row-level trigger.
- Update employee `3`'s salary by `+500`, commit, and query `salary_audit` to verify the recorded change.

## Database Objects Summary

| Object | Type | Owner | Description |
| :--- | :--- | :--- | :--- |
| `user_creator_role` | Role | `SYS` | Encapsulates user management privileges (`CREATE/ALTER/DROP USER`, `CREATE SESSION`). |
| `department` | Table | `user1` | Stores department IDs and names (`HR`, `IT`, `Finance`). |
| `employees` | Table | `user1` | Stores employee records with a foreign key (`fk_emp_dept`) referencing `department`. |
| `salary_audit` | Table | `user1` | Audit log capturing `emp_id`, `old_salary`, `new_salary`, and `change_date`. |
| `raise_salary` | Function | `user1` | Increases employee salaries in a given department by 10% and returns rows affected. |
| `avg_salary` | Function | `user1` | Returns the average salary for a specified department. |
| `total_salary` | Procedure | `user1` | Prints the total salary for a specified department via `DBMS_OUTPUT`. |
| `trg_salary_changes` | Trigger | `user1` | `AFTER UPDATE OF salary ON employees` trigger that inserts change history into `salary_audit`. |

## Notes

- **Running Statements in SQL Developer:** Line 7 of [`Sys_con.sql`](Sys_con.sql) omits a trailing semicolon (`;`) after `WITH ADMIN OPTION`. Execute statements individually with `Ctrl+Enter`, or append `;` before running as a script (`F5`).
- **Viewing `DBMS_OUTPUT`:** Ensure `SET SERVEROUTPUT ON;` is executed (or open **View → Dbms Output** in SQL Developer and attach the active connection) to view output from `total_salary` and the anonymous PL/SQL blocks.
- **Security:** Simple passwords (`123`) are used strictly for local educational/lab purposes and should never be used in production environments.

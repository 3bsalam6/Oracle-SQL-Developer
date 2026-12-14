CREATE ROLE user_creator_role;

GRANT CREATE SESSION,
      CREATE USER,
      ALTER USER,
      DROP USER to user_creator_role
    With Admin Option
       
CREATE USER manager IDENTIFIED BY "123"
  QUOTA UNLIMITED ON users;    
  
GRANT user_creator_role TO manager;  

GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE VIEW
   TO manager WITH ADMIN OPTION;
   
   
SELECT sid, serial#, username, status, blocking_session, event, seconds_in_wait
FROM   v$session
WHERE  username IN ('USER1','USER2')
ORDER  BY username;   

SELECT blocker.sid        AS blocker_sid,
       blocker.serial#    AS blocker_serial#,
       blocker.username   AS blocker_user,
       waiter.sid         AS waiting_sid,
       waiter.serial#     AS waiting_serial#,
       waiter.username    AS waiting_user,
       waiter.event       AS wait_event,
       waiter.seconds_in_wait
FROM   v$session waiter
JOIN   v$session blocker ON waiter.blocking_session = blocker.sid
WHERE  waiter.blocking_session IS NOT NULL;
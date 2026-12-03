/*
Name: Mukunzi Prince
ID: 20252IMA128
Group: B
Project: Campus Lost and Found Management System
*/

SET LINESIZE 76
SET PAGESIZE 40
SET TRIMSPOOL ON

COLUMN pdb_name FORMAT A36
COLUMN audit_id FORMAT 9999990 HEADING 'ID'
COLUMN audit_time FORMAT A19
COLUMN table_name FORMAT A12
COLUMN dml_action FORMAT A6 HEADING 'ACTION'
COLUMN decision FORMAT A8
COLUMN db_username FORMAT A16 HEADING 'DB_USER'
COLUMN audit_context FORMAT A74 WORD_WRAPPED FOLD_BEFORE HEADING 'APP USER AND REASON'

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name
FROM dual;

SELECT audit_id,
       TO_CHAR(audited_at, 'YYYY-MM-DD HH24:MI:SS') AS audit_time,
       table_name, dml_action, decision, db_username,
       NVL(app_username, '(SQL session)') || ' | ' || detail AS audit_context
FROM audit_log
WHERE decision = 'DENIED'
ORDER BY audited_at DESC, audit_id DESC
FETCH FIRST 10 ROWS ONLY;

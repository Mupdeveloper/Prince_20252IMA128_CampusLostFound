-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
-- Import CSV with SQL*Loader first. See data/README.md for both feed formats.
column con_name format a32
select sys_context('USERENV','CON_NAME') as con_name from dual;
select count(*) as incoming_survey_rows from stg_lost_found_raw;

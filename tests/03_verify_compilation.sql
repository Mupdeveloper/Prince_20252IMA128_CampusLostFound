-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set linesize 145 pagesize 50
show con_name
column name format a39
column type format a16
column text format a78
select type, name, line, position, text from user_errors order by name, sequence;
select object_type, count(*) as valid_objects from user_objects
where status='VALID' and object_type in ('PACKAGE','PACKAGE BODY','PROCEDURE','FUNCTION','TRIGGER','VIEW')
group by object_type order by object_type;
declare
  l_invalid number;
begin
  select count(*) into l_invalid from user_objects where status <> 'VALID';
  if l_invalid > 0 then
    raise_application_error(-20105, 'Schema has invalid objects. Inspect USER_ERRORS.');
  end if;
end;
/

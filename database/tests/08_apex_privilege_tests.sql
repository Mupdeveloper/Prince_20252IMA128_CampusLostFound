-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set linesize 140 pagesize 60 serveroutput on
show con_name
column grantee format a24
column table_name format a30
column privilege format a14
select grantee, table_name, privilege from dba_tab_privs
where grantee in ('LF_APEX','LF_APP_ROLE') and owner='PRINCE_ADMIN'
order by grantee, table_name;

declare
  l_count number;
begin
  select count(*) into l_count from dba_tab_privs
  where grantee in ('LF_APEX','LF_APP_ROLE') and owner='PRINCE_ADMIN'
    and (privilege in ('INSERT','UPDATE','DELETE') or
         (privilege='SELECT' and table_name in ('ITEM_REPORT','CLAIM','HANDOVER','AUDIT_LOG')));
  if l_count <> 0 then
    raise_application_error(-20987, 'The APEX runtime has direct operational table access.');
  end if;
  select count(*) into l_count from dba_role_privs
  where grantee='LF_APEX' and granted_role='DBA';
  if l_count <> 0 then raise_application_error(-20987, 'The APEX runtime has DBA.'); end if;
  dbms_output.put_line('PASS: LF_APEX has no DBA grant or direct access to protected operational tables.');
end;
/

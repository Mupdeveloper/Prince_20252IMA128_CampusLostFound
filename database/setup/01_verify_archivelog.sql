-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit sql.sqlcode
set linesize 140 pagesize 40
prompt CDB archive verification for B_20252IMA128_PRINCE_LF_DB
select name, open_mode, log_mode from v$database;
archive log list
declare
  l_mode v$database.log_mode%type;
begin
  select log_mode into l_mode from v$database;
  if l_mode <> 'ARCHIVELOG' then
    raise_application_error(-20100, 'Enable ARCHIVELOG on the dedicated CDB first. See the build guide.');
  end if;
end;
/

  Name: Mukunzi Prince 
  ID: 20252IMA128  Group: B 
 Project: Campus Lost and Found Management System

whenever sqlerror exit sql.sqlcode
set verify off linesize 145 pagesize 50
alter session set container = b_20252ima128_prince_lf_db;
create tablespace lf_data datafile size 100m autoextend on next 10m maxsize 1g;
create tablespace lf_idx datafile size 50m autoextend on next 10m maxsize 500m;
create temporary tablespace lf_temp tempfile size 50m autoextend on next 10m maxsize 500m;
accept schema_password char prompt 'Choose the PRINCE_ADMIN password for this local PDB: ' hide
SET DEFINE ON
SET VERIFY OFF
ACCEPT lf_owner_password CHAR PROMPT 'PRINCE_ADMIN password: ' HIDE
create user prince_admin IDENTIFIED BY "&lf_owner_password"
  default tablespace lf_data temporary tablespace lf_temp
  quota unlimited on lf_data quota unlimited on lf_idx;
UNDEFINE lf_owner_password
grant dba to prince_admin;
exec dbms_xdb_config.sethttpsport(5502)
show con_name
column tablespace_name format a22
column username format a22
column default_tablespace format a22
column temporary_tablespace format a22
select tablespace_name, contents, status
from dba_tablespaces where tablespace_name in ('LF_DATA','LF_IDX','LF_TEMP')
order by tablespace_name;
select username, default_tablespace, temporary_tablespace
from dba_users where username = 'PRINCE_ADMIN';
select dbms_xdb_config.gethttpsport https_port from dual;

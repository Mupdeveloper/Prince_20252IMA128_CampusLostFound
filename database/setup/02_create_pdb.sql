 Student Name: Mukunzi Prince 
 Student ID: 20252IMA128  Group: B 
Project: Campus Lost and Found Management System

whenever sqlerror exit sql.sqlcode
set verify off
prompt Run from CDB$ROOT with DB_CREATE_FILE_DEST already set.
accept seed_password char prompt 'Choose a password for the local PDB seed administrator: ' hide

SET DEFINE ON
SET VERIFY OFF
ACCEPT lf_seed_password CHAR PROMPT 'PDB seed administrator password: ' HIDE

create pluggable database b_20252ima128_prince_lf_db
  admin user pdb_seed_admin IDENTIFIED BY "&lf_seed_password"
UNDEFINE lf_seed_password
alter pluggable database b_20252ima128_prince_lf_db open;
alter pluggable database b_20252ima128_prince_lf_db save state;
alter system register;
column name format a32
select name, open_mode, restricted from v$pdbs
where name = 'B_20252IMA128_PRINCE_LF_DB';

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
alter session set container=b_20252ima128_prince_lf_db;
create user lf_apex no authentication default tablespace lf_data temporary tablespace lf_temp;
create role lf_app_role;
grant lf_app_role to lf_apex;

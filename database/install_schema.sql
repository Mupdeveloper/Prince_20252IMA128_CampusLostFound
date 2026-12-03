-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set serveroutput on
@@ddl/01_create_tables.sql
@@ddl/02_constraints.sql
@@ddl/04_views.sql
@@dml/04_npa_reference.sql

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
alter session set container=b_20252ima128_prince_lf_db;
begin
  apex_instance_admin.add_workspace(p_workspace_id=>831128, p_workspace=>'CAMPUS_LF', p_primary_schema=>'LF_APEX');
  commit;
end;
/

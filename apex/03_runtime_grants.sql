-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
-- Direct grants support APEX parsing. The role documents and tests the same runtime scope.
grant execute on pkg_lf_apex to lf_apex;
grant select on vw_lf_categories to lf_apex;
grant select on vw_lf_locations to lf_apex;
grant execute on pkg_lf_apex to lf_app_role;
grant select on vw_lf_categories to lf_app_role;
grant select on vw_lf_locations to lf_app_role;

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set serveroutput on
@@../plsql/functions/fn_is_valid_status_transition.sql
@@../plsql/functions/fn_summarize_items_by_status.sql
@@../plsql/functions/fn_calc_recovery_hours.sql
@@../plsql/functions/fn_location_recovery_rate.sql
@@../plsql/packages/pkg_lost_found_mgmt.sql
@@../plsql/procedures/sp_register_item_report.sql
@@../plsql/procedures/sp_submit_claim.sql
@@../plsql/procedures/sp_record_claim_decision.sql
@@../plsql/procedures/sp_complete_handover.sql
@@tests/03_verify_compilation.sql

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace procedure sp_record_claim_decision(p_officer_id in number, p_claim_id in number,
  p_decision in varchar2, p_report_status out varchar2) authid definer is
begin
  pkg_lost_found_mgmt.record_claim_decision(p_officer_id, p_claim_id, p_decision, p_report_status);
end;
/
show errors

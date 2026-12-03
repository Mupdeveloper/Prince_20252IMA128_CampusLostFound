-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace procedure sp_complete_handover(p_officer_id in number, p_claim_id in number,
  p_verification_code in out varchar2, p_handover_id out number) authid definer is
begin
  pkg_lost_found_mgmt.complete_handover(p_officer_id, p_claim_id, p_verification_code, p_handover_id);
end;
/
show errors

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace procedure sp_submit_claim(p_actor_id in number, p_report_id in number,
  p_method in varchar2, p_claim_id out number) authid definer is
begin
  pkg_lost_found_mgmt.submit_claim(p_actor_id, p_report_id, p_method, p_claim_id);
end;
/
show errors

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace procedure sp_register_item_report(p_actor_id in number, p_report_type in varchar2,
  p_category_id in number, p_location_id in number, p_summary in varchar2, p_report_id out number)
authid definer is
begin
  pkg_lost_found_mgmt.register_item_report(p_actor_id, p_report_type, p_category_id, p_location_id,
                                         p_summary, p_report_id);
end;
/
show errors

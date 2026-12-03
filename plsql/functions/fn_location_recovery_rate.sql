-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace function fn_location_recovery_rate(p_location_id in number)
return number is
  l_rate number;
begin
  select round(100 * count(h.handover_id) / nullif(count(*), 0), 2) into l_rate
  from item_report r left join handover h on h.report_id = r.report_id
  where r.location_id = p_location_id and r.report_type = 'FOUND';
  return l_rate;
end;
/
show errors

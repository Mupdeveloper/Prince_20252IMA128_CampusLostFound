-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace function fn_calc_recovery_hours(p_report_id in number)
return number is
  l_hours number;
begin
  select round((cast(h.handover_timestamp as date) - cast(r.report_date as date)) * 24, 2)
  into l_hours
  from item_report r left join handover h on h.report_id = r.report_id
  where r.report_id = p_report_id;
  return l_hours;
exception
  when no_data_found then return null;
end;
/
show errors

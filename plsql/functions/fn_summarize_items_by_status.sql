-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace function fn_summarize_items_by_status(p_status in varchar2)
return number is
  l_status varchar2(32767) := upper(trim(p_status));
  l_count number;
begin
  if l_status is null or l_status not in ('OPEN','MATCHED','CLAIMED','HANDED_OVER','CLOSED') then
    raise_application_error(-20010, 'Select a valid report status.');
  end if;
  select count(*) into l_count from item_report where current_status = l_status;
  return l_count;
end;
/
show errors

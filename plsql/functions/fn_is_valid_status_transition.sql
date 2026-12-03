-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace function fn_is_valid_status_transition (
  p_old_status in varchar2, p_new_status in varchar2
) return number deterministic is
begin
  return case
    when p_old_status = 'OPEN' and p_new_status in ('MATCHED','CLOSED') then 1
    when p_old_status = 'MATCHED' and p_new_status in ('CLAIMED','CLOSED') then 1
    when p_old_status = 'CLAIMED' and p_new_status = 'HANDED_OVER' then 1
    when p_old_status = 'HANDED_OVER' and p_new_status = 'CLOSED' then 1
    else 0
  end;
end;
/
show errors

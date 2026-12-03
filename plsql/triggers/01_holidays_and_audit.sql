-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace function fn_is_dml_restricted(
  p_eval_date in date default cast(systimestamp at time zone 'Africa/Kigali' as date),
  p_reference_date in date default null
) return varchar2 authid definer is
  l_day date := trunc(p_eval_date);
  l_upcoming date := trunc(add_months(nvl(p_reference_date, p_eval_date), 1), 'MM');
  l_holiday holidays.holiday_name%type;
begin
  if l_day is null then
    return 'DENIED: The evaluation date is required.';
  end if;
  if l_day - trunc(l_day, 'IW') between 0 and 4 then
    return 'DENIED: DML operations are blocked on weekdays (Monday-Friday).';
  end if;
  begin
    select holiday_name into l_holiday from holidays where holiday_date = l_day;
  exception
    when no_data_found then return 'ALLOWED';
  end;
  if trunc(l_day, 'MM') = l_upcoming then
    return 'DENIED: DML blocked on upcoming-month public holiday (' || l_holiday || ').';
  end if;
  return 'DENIED: DML blocked on public holiday (' || l_holiday || ').';
end;
/
show errors

create or replace procedure sp_log_audit(
  p_table in varchar2, p_action in varchar2, p_decision in varchar2, p_detail in varchar2
) authid definer is
  pragma autonomous_transaction;
begin
  insert into audit_log (table_name, dml_action, decision, db_username, app_username, detail)
  values (p_table, p_action, p_decision, sys_context('USERENV','SESSION_USER'),
          sys_context('APEX$SESSION','APP_USER'), p_detail);
  commit;
exception
  when others then
    rollback;
    raise;
end;
/
show errors

create or replace procedure sp_guard_lf_dml(p_table in varchar2, p_action in varchar2)
authid definer is
  l_outcome varchar2(240) := fn_is_dml_restricted();
begin
  if l_outcome = 'ALLOWED' then
    sp_log_audit(p_table, p_action, 'ALLOWED', 'Temporal policy allowed the statement.');
  else
    sp_log_audit(p_table, p_action, 'DENIED', l_outcome);
    raise_application_error(-20001, l_outcome);
  end if;
end;
/
show errors

create or replace trigger trg_audit_log_immutable
before update or delete on audit_log
begin
  raise_application_error(-20016, 'Audit records are append-only.');
end;
/
show errors

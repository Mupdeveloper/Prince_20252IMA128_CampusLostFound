-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace trigger trg_item_report_status_hist
after update of current_status on item_report
for each row
declare
  l_actor_id number;
  l_reason status_history.change_reason%type;
begin
  if :old.current_status <> :new.current_status then
    if fn_is_valid_status_transition(:old.current_status, :new.current_status) = 0 then
      raise_application_error(-20012, 'This report status transition is invalid.');
    end if;
    pkg_lost_found_mgmt.get_status_context(:new.report_id, l_actor_id, l_reason);
    if l_actor_id is null then
      raise_application_error(-20016, 'Use the workflow API to change report status.');
    end if;
    insert into status_history (report_id, old_status, new_status, changed_by, changed_at, change_reason)
    values (:new.report_id, :old.current_status, :new.current_status, l_actor_id,
            cast(systimestamp at time zone 'Africa/Kigali' as timestamp), l_reason);
  end if;
end;
/
show errors

create or replace trigger trg_status_history_immutable
before update or delete on status_history
begin
  raise_application_error(-20016, 'Status history is append-only.');
end;
/
show errors

create or replace trigger trg_cmp_protect_item_report
for insert or update or delete on item_report
compound trigger
  before statement is
  begin
    if inserting then sp_guard_lf_dml('ITEM_REPORT','INSERT');
    elsif updating then sp_guard_lf_dml('ITEM_REPORT','UPDATE');
    else sp_guard_lf_dml('ITEM_REPORT','DELETE');
    end if;
  end before statement;
end trg_cmp_protect_item_report;
/
show errors

create or replace trigger trg_protect_claim
before insert or update or delete on claim
begin
  if inserting then sp_guard_lf_dml('CLAIM','INSERT');
  elsif updating then sp_guard_lf_dml('CLAIM','UPDATE');
  else sp_guard_lf_dml('CLAIM','DELETE');
  end if;
end;
/
show errors

create or replace trigger trg_protect_handover
before insert or update or delete on handover
begin
  if inserting then sp_guard_lf_dml('HANDOVER','INSERT');
  elsif updating then sp_guard_lf_dml('HANDOVER','UPDATE');
  else sp_guard_lf_dml('HANDOVER','DELETE');
  end if;
end;
/
show errors

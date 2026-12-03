-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
-- Install only on a fresh demonstration schema before temporal triggers are compiled.
set serveroutput on
declare
  l_student number;
  l_staff number;
  l_officer number;
  l_supervisor number;
  l_report number;
  l_claim number;
  l_status varchar2(12);
  l_verification varchar2(48);
  l_handover number;
  l_actor_count number;
  l_time timestamp := cast(systimestamp at time zone 'Africa/Kigali' as timestamp);
begin
  select count(*) into l_actor_count from system_actor;
  if l_actor_count > 0 then
    raise_application_error(-20101, 'The demo seed requires an empty actor table.');
  end if;
  insert into system_actor (actor_role, department_code) values ('STUDENT','DEMO') returning actor_id into l_student;
  insert into system_actor (actor_role, department_code) values ('STAFF','DEMO') returning actor_id into l_staff;
  insert into system_actor (actor_role, department_code) values ('OFFICER','DEMO') returning actor_id into l_officer;
  insert into system_actor (actor_role, department_code) values ('SUPERVISOR','DEMO') returning actor_id into l_supervisor;
  insert into apex_actor_account values ('DEMO_STUDENT', l_student);
  insert into apex_actor_account values ('DEMO_STAFF', l_staff);
  insert into apex_actor_account values ('DEMO_OFFICER', l_officer);
  insert into apex_actor_account values ('DEMO_SUPERVISOR', l_supervisor);

  for r in (
    select row_number() over (order by c.category_id, l.location_id) as rn,
           c.category_id, l.location_id, c.category_name, l.building_name
    from item_category c cross join campus_location l
  ) loop
    sp_register_item_report(l_student, case when mod(r.rn, 4) = 0 then 'LOST' else 'FOUND' end,
      r.category_id, r.location_id, 'Demo ' || lower(r.category_name) || ' near ' || r.building_name, l_report);
    update item_report set report_date = l_time - numtodsinterval(2 * r.rn, 'DAY') where report_id = l_report;
    insert into status_history (report_id, new_status, changed_by, changed_at, change_reason)
    select report_id, 'OPEN', l_student, report_date, 'Demo report registered'
    from item_report where report_id = l_report;
    if mod(r.rn, 4) <> 0 and mod(r.rn, 3) <> 1 then
      sp_submit_claim(l_staff, l_report, 'DESCRIPTION', l_claim);
      if mod(r.rn, 3) = 0 then
        sp_record_claim_decision(l_officer, l_claim, 'APPROVED', l_status);
        l_verification := null;
        sp_complete_handover(l_officer, l_claim, l_verification, l_handover);
        update handover set handover_timestamp = l_time - numtodsinterval(2 * r.rn - 2, 'DAY')
        where handover_id = l_handover;
      end if;
      update claim set claim_date = l_time - numtodsinterval(2 * r.rn - 1, 'DAY') where claim_id = l_claim;
      insert into status_history (report_id, old_status, new_status, changed_by, changed_at, change_reason)
      values (l_report, 'OPEN', 'MATCHED', l_staff, l_time - numtodsinterval(2 * r.rn - 1,'DAY'), 'Demo claim submitted');
      if mod(r.rn, 3) = 0 then
        insert into status_history (report_id, old_status, new_status, changed_by, changed_at, change_reason)
        values (l_report, 'MATCHED', 'CLAIMED', l_officer, l_time - numtodsinterval(2 * r.rn - 1,'DAY'), 'Demo claim approved');
        insert into status_history (report_id, old_status, new_status, changed_by, changed_at, change_reason)
        values (l_report, 'CLAIMED', 'HANDED_OVER', l_officer, l_time - numtodsinterval(2 * r.rn - 2,'DAY'), 'Demo handover');
      end if;
    end if;
  end loop;
  commit;
  dbms_output.put_line('Created 36 fictional workflow reports and four demo role mappings.');
end;
/

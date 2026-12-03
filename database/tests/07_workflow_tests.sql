-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set serveroutput on size unlimited
show con_name
declare
  l_student number;
  l_staff number;
  l_officer number;
  l_category number;
  l_location number;
  l_report number;
  l_claim number;
  l_competing_claim number;
  l_handover number;
  l_status varchar2(12);
  l_code varchar2(48);
  l_count number;
begin
  select min(actor_id) into l_student from system_actor where actor_role='STUDENT';
  select min(actor_id) into l_staff from system_actor where actor_role='STAFF';
  select min(actor_id) into l_officer from system_actor where actor_role='OFFICER';
  select min(category_id) into l_category from item_category;
  select min(location_id) into l_location from campus_location;
  sp_register_item_report(l_student,'FOUND',l_category,l_location,'Workflow test fixture',l_report);
  sp_submit_claim(l_student,l_report,'DESCRIPTION',l_claim);
  sp_submit_claim(l_staff,l_report,'OFFICER_CHECK',l_competing_claim);
  begin
    sp_record_claim_decision(l_student,l_claim,'APPROVED',l_status);
    raise_application_error(-20989,'A reporter was able to adjudicate.');
  exception when others then
    if sqlcode <> -20011 then raise; end if;
  end;
  begin
    sp_complete_handover(l_officer,l_claim,l_code,l_handover);
    raise_application_error(-20989,'The pending claim could be handed over.');
  exception when others then
    if sqlcode <> -20014 then raise; end if;
  end;
  sp_record_claim_decision(l_officer,l_claim,'APPROVED',l_status);
  select claim_status into l_status from claim where claim_id=l_competing_claim;
  if l_status <> 'REJECTED' then raise_application_error(-20989,'Competing claim was not closed.'); end if;
  sp_complete_handover(l_officer,l_claim,l_code,l_handover);
  select current_status into l_status from item_report where report_id=l_report;
  if l_status <> 'HANDED_OVER' or l_code is null or l_handover is null then
    raise_application_error(-20989,'Verified handover did not complete.');
  end if;
  if fn_calc_recovery_hours(l_report) is null then
    raise_application_error(-20989,'Recovery hours are missing.');
  end if;
  select count(*) into l_count from user_triggers
  where trigger_name='TRG_ITEM_REPORT_STATUS_HIST' and status='ENABLED';
  if l_count=1 then
    select count(*) into l_count from status_history where report_id=l_report;
    if l_count <> 3 then raise_application_error(-20989,'Expected three automatic transitions.'); end if;
    dbms_output.put_line('PASS: automatic history recorded three role-attributed transitions');
  end if;
  dbms_output.put_line('PASS: register, submit, officer-only approval, competing-claim closure and handover');
  rollback;
end;
/

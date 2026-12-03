-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set serveroutput on size unlimited
set linesize 150 pagesize 60
show con_name

declare
  l_expected varchar2(7);
  l_id_floor number;
  l_logged number;
  l_report_id number;
  l_actor number;
  l_old item_report.current_status%type;
  l_reason varchar2(240);
  l_cursor sys_refcursor;

  procedure check_policy(p_day in date, p_ref in date, p_expected in varchar2) is
    l_outcome varchar2(240) := fn_is_dml_restricted(p_day, p_ref);
  begin
    if l_outcome not like p_expected || '%' then
      raise_application_error(-20995, 'Unexpected policy result on ' || to_char(p_day,'YYYY-MM-DD') || ': ' || l_outcome);
    end if;
    dbms_output.put_line(to_char(p_day,'YYYY-MM-DD') || ' | ' || l_outcome);
  end;
begin
  savepoint calendar_matrix;
  delete from holidays where holiday_date between date '2098-01-03' and date '2098-01-10';
  insert into holidays(holiday_date,holiday_name) values(date '2098-01-04','Test-only holiday');
  for i in 0 .. 4 loop
    check_policy(date '2098-01-06' + i, date '2097-12-15', 'DENIED');
  end loop;
  check_policy(date '2098-01-04', date '2097-12-15', 'DENIED: DML blocked on upcoming-month');
  check_policy(date '2098-01-05', date '2097-12-15', 'ALLOWED');
  check_policy(date '2098-01-11', date '2097-12-15', 'ALLOWED');
  rollback to calendar_matrix;

  select nvl(max(audit_id),0) into l_id_floor from audit_log;
  l_reason := fn_is_dml_restricted();
  l_expected := case when l_reason = 'ALLOWED' then 'ALLOWED' else 'DENIED' end;
  for r in (
    select 'ITEM_REPORT' tab, 'update item_report set item_summary=item_summary where 1=0' stmt from dual
    union all select 'CLAIM', 'update claim set verification_method=verification_method where 1=0' from dual
    union all select 'HANDOVER', 'update handover set verification_code=verification_code where 1=0' from dual
  ) loop
    begin
      execute immediate r.stmt;
      if l_expected = 'DENIED' then raise_application_error(-20996, 'Missing -20001 for ' || r.tab); end if;
    exception
      when others then
        if sqlcode <> -20001 or l_expected <> 'DENIED' then raise; end if;
        dbms_output.put_line(r.tab || ' ' || sqlerrm);
    end;
  end loop;
  rollback;
  select count(distinct table_name) into l_logged from audit_log
  where audit_id > l_id_floor and decision = l_expected and db_username = user
    and table_name in ('ITEM_REPORT','CLAIM','HANDOVER') and dml_action = 'UPDATE';
  if l_logged <> 3 then
    raise_application_error(-20997, 'Expected audit evidence for all three protected tables after rollback.');
  end if;
  dbms_output.put_line('PASS: ' || l_expected || ' statement logs survive caller rollback on all three tables');

  pkg_lost_found_mgmt.search_found(null, null, 'literal search text', 'RECENT', l_cursor);
  close l_cursor;
  begin
    pkg_lost_found_mgmt.search_found(null, null, null, 'UNSUPPORTED', l_cursor);
    raise_application_error(-20998, 'Sort validation did not run.');
  exception
    when others then
      if sqlcode <> -20015 then raise; end if;
  end;
  dbms_output.put_line('PASS: bound search and rejected unknown sort key');

  if l_expected = 'ALLOWED' then
    select min(report_id) into l_report_id from item_report where current_status = 'OPEN' and report_type = 'FOUND';
    select min(actor_id) into l_actor from system_actor where actor_role = 'OFFICER' and is_active = 'Y';
    if l_report_id is not null and l_actor is not null then
      savepoint history_test;
      pkg_lost_found_mgmt.close_report(l_actor, l_report_id);
      select old_status into l_old from status_history
      where report_id = l_report_id and new_status = 'CLOSED' and changed_by = l_actor;
      if l_old <> 'OPEN' then raise_application_error(-20999, 'Unexpected history state.'); end if;
      rollback to history_test;
      dbms_output.put_line('PASS: attributed row history joins the caller transaction');
    end if;
  end if;
end;
/
select audit_id, table_name, dml_action, decision from audit_log
order by audit_id desc fetch first 8 rows only;

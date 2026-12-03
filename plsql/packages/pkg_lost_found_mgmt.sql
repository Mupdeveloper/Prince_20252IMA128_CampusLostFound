-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace package pkg_lost_found_mgmt authid definer as
  procedure register_item_report(p_actor_id in number, p_report_type in varchar2,
    p_category_id in number, p_location_id in number, p_summary in varchar2, p_report_id out number);
  procedure submit_claim(p_actor_id in number, p_report_id in number,
    p_method in varchar2, p_claim_id out number);
  procedure record_claim_decision(p_officer_id in number, p_claim_id in number,
    p_decision in varchar2, p_report_status out varchar2);
  procedure complete_handover(p_officer_id in number, p_claim_id in number,
    p_verification_code in out varchar2, p_handover_id out number);
  procedure close_report(p_officer_id in number, p_report_id in number);
  procedure get_status_context(p_report_id in number, p_actor_id out number, p_reason out varchar2);
  procedure search_found(p_category_id in number, p_location_id in number,
    p_keyword in varchar2, p_sort_key in varchar2, p_results out sys_refcursor);
end;
/
show errors

create or replace package body pkg_lost_found_mgmt as
  g_report_id number;
  g_actor_id number;
  g_reason status_history.change_reason%type;

  procedure pr_assert_valid_actor_and_state(p_actor_id in number,
    p_requires_officer in boolean, p_old_status in varchar2 default null,
    p_new_status in varchar2 default null) is
    l_role system_actor.actor_role%type;
  begin
    select actor_role into l_role from system_actor
    where actor_id = p_actor_id and is_active = 'Y';
    if p_requires_officer and l_role <> 'OFFICER' then
      raise_application_error(-20011, 'The operation requires an active lost and found officer.');
    end if;
    if not p_requires_officer and l_role not in ('STUDENT','STAFF','OFFICER') then
      raise_application_error(-20011, 'The account cannot report items or submit claims.');
    end if;
    if p_new_status is not null
       and fn_is_valid_status_transition(p_old_status, p_new_status) = 0 then
      raise_application_error(-20012, 'This report status transition is invalid.');
    end if;
  exception
    when no_data_found then
      raise_application_error(-20011, 'The account is missing or inactive.');
  end;

  procedure clear_status_context is
  begin
    g_report_id := null;
    g_actor_id := null;
    g_reason := null;
  end;

  procedure get_status_context(p_report_id in number, p_actor_id out number, p_reason out varchar2) is
  begin
    p_actor_id := null;
    p_reason := null;
    if p_report_id = g_report_id then
      p_actor_id := g_actor_id;
      p_reason := g_reason;
    end if;
  end;

  procedure set_report_status(p_report_id in number, p_actor_id in number,
    p_new_status in varchar2, p_reason in varchar2) is
  begin
    g_report_id := p_report_id;
    g_actor_id := p_actor_id;
    g_reason := p_reason;
    update item_report set current_status = p_new_status where report_id = p_report_id;
    clear_status_context;
  exception
    when others then
      clear_status_context;
      raise;
  end;

  procedure lock_report_for_claim(p_claim_id in number,
    p_report_id out number, p_report_status out varchar2, p_claim_status out varchar2) is
  begin
    select report_id into p_report_id from claim where claim_id = p_claim_id;
    select current_status into p_report_status from item_report
    where report_id = p_report_id for update;
    select claim_status into p_claim_status from claim
    where claim_id = p_claim_id and report_id = p_report_id for update;
  exception
    when no_data_found then
      raise_application_error(-20014, 'The claim or associated report does not exist.');
  end;

  procedure register_item_report(p_actor_id in number, p_report_type in varchar2,
    p_category_id in number, p_location_id in number, p_summary in varchar2, p_report_id out number) is
    l_type varchar2(32767) := upper(trim(p_report_type));
  begin
    pr_assert_valid_actor_and_state(p_actor_id, false);
    if l_type is null or l_type not in ('LOST','FOUND') then
      raise_application_error(-20013, 'Select LOST or FOUND.');
    end if;
    if trim(p_summary) is null or lengthb(trim(p_summary)) > 240 then
      raise_application_error(-20013, 'Enter a non-identifying description of at most 240 bytes.');
    end if;
    insert into item_report (report_type, category_id, location_id, reported_by, item_summary, report_date)
    values (l_type, p_category_id, p_location_id, p_actor_id, trim(p_summary),
            cast(systimestamp at time zone 'Africa/Kigali' as timestamp))
    returning report_id into p_report_id;
  end;

  procedure submit_claim(p_actor_id in number, p_report_id in number,
    p_method in varchar2, p_claim_id out number) is
    l_status item_report.current_status%type;
    l_type item_report.report_type%type;
    l_method varchar2(32767) := upper(trim(p_method));
    l_previous number;
  begin
    savepoint lf_submit;
    pr_assert_valid_actor_and_state(p_actor_id, false);
    if l_method is null or l_method not in ('DESCRIPTION','PROOF_OF_PURCHASE','OFFICER_CHECK') then
      raise_application_error(-20013, 'Select a valid verification method.');
    end if;
    select report_type, current_status into l_type, l_status from item_report
    where report_id = p_report_id for update;
    if l_type <> 'FOUND' or l_status not in ('OPEN','MATCHED') then
      raise_application_error(-20014, 'The found report is not accepting claims.');
    end if;
    select count(*) into l_previous from claim
    where report_id = p_report_id and claimant_id = p_actor_id and claim_status = 'PENDING';
    if l_previous > 0 then
      raise_application_error(-20014, 'You already have a pending claim for this report.');
    end if;
    insert into claim (report_id, claimant_id, verification_method, claim_date)
    values (p_report_id, p_actor_id, l_method, cast(systimestamp at time zone 'Africa/Kigali' as timestamp))
    returning claim_id into p_claim_id;
    if l_status = 'OPEN' then
      pr_assert_valid_actor_and_state(p_actor_id, false, l_status, 'MATCHED');
      set_report_status(p_report_id, p_actor_id, 'MATCHED', 'Ownership claim submitted');
    end if;
  exception
    when no_data_found then
      rollback to lf_submit;
      raise_application_error(-20014, 'The report does not exist.');
    when others then
      rollback to lf_submit;
      raise;
  end;

  procedure record_claim_decision(p_officer_id in number, p_claim_id in number,
    p_decision in varchar2, p_report_status out varchar2) is
    l_report_id number;
    l_claim_status claim.claim_status%type;
    l_decision varchar2(32767) := upper(trim(p_decision));
  begin
    savepoint lf_decide;
    pr_assert_valid_actor_and_state(p_officer_id, true);
    if l_decision is null or l_decision not in ('APPROVED','REJECTED') then
      raise_application_error(-20013, 'Select APPROVED or REJECTED.');
    end if;
    lock_report_for_claim(p_claim_id, l_report_id, p_report_status, l_claim_status);
    if l_claim_status <> 'PENDING' or p_report_status <> 'MATCHED' then
      raise_application_error(-20014, 'Only a pending claim for a matched report can be decided.');
    end if;
    update claim set claim_status = l_decision, reviewed_by = p_officer_id where claim_id = p_claim_id;
    if l_decision = 'APPROVED' then
      pr_assert_valid_actor_and_state(p_officer_id, true, p_report_status, 'CLAIMED');
      update claim set claim_status = 'REJECTED', reviewed_by = p_officer_id
      where report_id = l_report_id and claim_status = 'PENDING';
      set_report_status(l_report_id, p_officer_id, 'CLAIMED', 'Officer approved verified ownership');
      p_report_status := 'CLAIMED';
    end if;
  exception
    when others then
      rollback to lf_decide;
      raise;
  end;

  procedure complete_handover(p_officer_id in number, p_claim_id in number,
    p_verification_code in out varchar2, p_handover_id out number) is
    l_report_id number;
    l_report_status item_report.current_status%type;
    l_claim_status claim.claim_status%type;
    l_code varchar2(32767) := trim(p_verification_code);
  begin
    savepoint lf_handover;
    pr_assert_valid_actor_and_state(p_officer_id, true);
    lock_report_for_claim(p_claim_id, l_report_id, l_report_status, l_claim_status);
    if l_claim_status <> 'APPROVED' then
      raise_application_error(-20014, 'Handover requires an approved claim.');
    end if;
    pr_assert_valid_actor_and_state(p_officer_id, true, l_report_status, 'HANDED_OVER');
    l_code := coalesce(l_code, rawtohex(sys_guid()));
    if not regexp_like(l_code, '^[A-Za-z0-9-]{6,48}$') then
      raise_application_error(-20013, 'Use 6 to 48 letters, digits or hyphens for verification.');
    end if;
    insert into handover (claim_id, report_id, officer_id, verification_code, handover_timestamp)
    values (p_claim_id, l_report_id, p_officer_id, l_code,
            cast(systimestamp at time zone 'Africa/Kigali' as timestamp))
    returning handover_id into p_handover_id;
    p_verification_code := l_code;
    set_report_status(l_report_id, p_officer_id, 'HANDED_OVER', 'Verified physical handover recorded');
  exception
    when others then
      rollback to lf_handover;
      raise;
  end;

  procedure close_report(p_officer_id in number, p_report_id in number) is
    l_status item_report.current_status%type;
  begin
    savepoint lf_close;
    pr_assert_valid_actor_and_state(p_officer_id, true);
    select current_status into l_status from item_report where report_id = p_report_id for update;
    pr_assert_valid_actor_and_state(p_officer_id, true, l_status, 'CLOSED');
    update claim set claim_status = 'REJECTED', reviewed_by = p_officer_id
    where report_id = p_report_id and claim_status = 'PENDING';
    set_report_status(p_report_id, p_officer_id, 'CLOSED', 'Officer closed the report');
  exception
    when no_data_found then
      rollback to lf_close;
      raise_application_error(-20014, 'The report does not exist.');
    when others then
      rollback to lf_close;
      raise;
  end;

  procedure search_found(p_category_id in number, p_location_id in number,
    p_keyword in varchar2, p_sort_key in varchar2, p_results out sys_refcursor) is
    l_sort varchar2(30);
    l_sql varchar2(2000);
  begin
    l_sort := case upper(trim(p_sort_key))
      when 'CATEGORY' then 'CATEGORY_NAME'
      when 'LOCATION' then 'BUILDING_NAME'
      when 'RECENT' then 'REPORT_DATE'
      else null end;
    if l_sort is null then
      raise_application_error(-20015, 'Select a supported search sort key.');
    end if;
    l_sql := 'select report_id, category_name, building_name, item_summary, report_date, current_status '
      || 'from vw_open_found_items where (:category_missing is null or category_id = :category_filter) '
      || 'and (:location_missing is null or location_id = :location_filter) '
      || 'and (:term_missing is null or instr(upper(item_summary), upper(:term_filter)) > 0) '
      || 'order by ' || dbms_assert.simple_sql_name(l_sort) || ' desc, report_id desc';
    open p_results for l_sql using p_category_id, p_category_id, p_location_id, p_location_id,
                                   p_keyword, p_keyword;
  end;
end;
/
show errors

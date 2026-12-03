-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set define off
create or replace package pkg_lf_apex authid definer as
  function render_heading(p_page in number) return clob;
  function render_dashboard return clob;
  function render_search(p_category in number, p_location in number, p_keyword in varchar2) return clob;
  function render_officer_queue return clob;
  function render_reference return clob;
  function is_officer return boolean;
  procedure register_report(p_type in varchar2, p_category in number, p_location in number,
    p_summary in varchar2, p_id out number);
  procedure submit_claim(p_report in number, p_method in varchar2, p_id out number);
  procedure review_claim(p_claim in number, p_decision in varchar2);
  procedure complete_handover(p_claim in number, p_code in varchar2, p_id out number);
end;
/
show errors

create or replace package body pkg_lf_apex as
  function actor_id(p_required in varchar2 default null) return number is
    l_actor number;
  begin
    select a.actor_id into l_actor
    from apex_actor_account m join system_actor a on a.actor_id=m.actor_id
    where m.app_username=upper(sys_context('APEX$SESSION','APP_USER'))
      and sys_context('APEX$SESSION','APP_ID') is not null
      and a.is_active='Y' and (p_required is null or a.actor_role=p_required);
    return l_actor;
  exception
    when no_data_found then
      raise_application_error(-20011, 'Your campus account does not have access to this action.');
  end;

  function is_officer return boolean is
    l_actor number;
  begin
    l_actor := actor_id('OFFICER');
    return l_actor is not null;
  exception
    when others then
      if sqlcode = -20011 then return false; end if;
      raise;
  end;

  function esc(p_value in varchar2) return varchar2 is
  begin
    return apex_escape.html(p_value);
  end;

  function render_heading(p_page in number) return clob is
    l_title varchar2(80);
  begin
    l_title := case p_page
      when 1 then 'Campus recovery overview'
      when 2 then 'Search found items'
      when 3 then 'Report a lost or found item'
      when 4 then 'Submit an ownership claim'
      when 5 then 'Officer desk'
      when 6 then 'Found-property reference data' end;
    return to_clob('<h1>') || esc(l_title) || '</h1>';
  end;

  function column_heading(p_label in varchar2) return varchar2 is
  begin
    return '<th class="t-Report-colHead" scope="col">' || esc(p_label) || '</th>';
  end;

  function table_start(p_label in varchar2, p_headers in varchar2) return varchar2 is
  begin
    return '<div class="t-Report t-Report--stretch t-Report--horizontalBorders">'
      || '<div class="t-Report-wrap"><div class="t-Report-tableWrap">'
      || '<table class="t-Report-report" aria-label="' || apex_escape.html_attribute(p_label) || '">'
      || '<thead><tr>' || p_headers || '</tr></thead><tbody>';
  end;

  function table_end return varchar2 is
  begin
    return '</tbody></table></div></div></div>';
  end;

  function cell(p_content in varchar2) return varchar2 is
  begin
    return '<td class="t-Report-cell">' || esc(p_content) || '</td>';
  end;

  function metric_row(p_label in varchar2, p_value in varchar2) return varchar2 is
  begin
    return '<tr><th class="t-Report-cell" scope="row">' || esc(p_label) || '</th>'
      || cell(nvl(p_value, '—')) || '</tr>';
  end;

  function render_dashboard return clob is
    l_summary vw_recovery_outcomes_summary%rowtype;
    l_html clob;
    l_denied number;
    l_actor_id number;
    l_role system_actor.actor_role%type;
  begin
    select * into l_summary from vw_recovery_outcomes_summary;
    l_html := to_clob(table_start('Campus recovery metrics', column_heading('Metric') || column_heading('Value')))
      || metric_row('Open reports',to_char(l_summary.open_reports))
      || metric_row('Found items awaiting claims',to_char(l_summary.found_awaiting_claims))
      || metric_row('Verified handovers',to_char(l_summary.verified_handovers))
      || metric_row('Recovery rate',case when l_summary.recovery_rate_pct is not null
                                     then to_char(l_summary.recovery_rate_pct) || '%' end)
      || metric_row('Average turnaround',case when l_summary.avg_recovery_hours is not null
                                          then to_char(l_summary.avg_recovery_hours) || ' h' end)
      || table_end
      || '<p>Recovery rate uses all found reports as the denominator.</p>'
      || '<h3>Monthly recovery by category</h3>'
      || table_start('Monthly recovery by category',
        column_heading('Report month') || column_heading('Category') || column_heading('Found reports')
        || column_heading('Handovers') || column_heading('Recovery'));
    for r in (select * from vw_monthly_category_trends order by report_month desc, category_name fetch first 24 rows only) loop
      l_html := l_html || '<tr>' || cell(to_char(r.report_month,'YYYY-MM')) || cell(r.category_name)
        || cell(to_char(r.found_reports)) || cell(to_char(r.verified_handovers))
        || cell(case when r.recovery_rate_pct is null then '—' else to_char(r.recovery_rate_pct) || '%' end) || '</tr>';
    end loop;
    l_html := l_html || table_end;
    begin
      l_actor_id := actor_id();
      select actor_role into l_role from system_actor a where a.actor_id=l_actor_id;
    exception when others then
      if sqlcode <> -20011 then raise; end if;
    end;
    if l_role in ('SUPERVISOR','OFFICER') then
      select count(*) into l_denied from audit_log where decision='DENIED' and audited_at > systimestamp - interval '7' day;
      l_html := l_html || '<p>Write attempts denied over the last seven days: ' || l_denied || '</p>';
    end if;
    return l_html;
  end;

  function render_search(p_category in number, p_location in number, p_keyword in varchar2) return clob is
    l_cursor sys_refcursor;
    l_id number;
    l_category varchar2(60);
    l_location varchar2(80);
    l_summary varchar2(240);
    l_date timestamp;
    l_status varchar2(12);
    l_count number := 0;
    l_html clob := to_clob(table_start('Found items',
        column_heading('Report') || column_heading('Item') || column_heading('Category')
        || column_heading('Location') || column_heading('Reported') || column_heading('Status')));
  begin
    pkg_lost_found_mgmt.search_found(p_category,p_location,trim(p_keyword),'RECENT',l_cursor);
    loop
      fetch l_cursor into l_id,l_category,l_location,l_summary,l_date,l_status;
      exit when l_cursor%notfound or l_count = 100;
      l_count := l_count + 1;
      l_html := l_html || '<tr>' || cell(to_char(l_id)) || cell(l_summary) || cell(l_category)
        || cell(l_location) || cell(to_char(l_date,'YYYY-MM-DD')) || cell(l_status) || '</tr>';
    end loop;
    close l_cursor;
    if l_count=0 then l_html := l_html || '<tr><td class="t-Report-cell" colspan="6">No matching found items.</td></tr>'; end if;
    return l_html || table_end || '<p>Showing up to 100 most recent matches.</p>';
  exception
    when others then
      if l_cursor%isopen then close l_cursor; end if;
      raise;
  end;

  function render_officer_queue return clob is
    l_html clob;
    l_count number := 0;
  begin
    if not is_officer then return '<p>Only officers can view the claim queue.</p>'; end if;
    l_html := to_clob(table_start('Pending claims and approved handovers',
        column_heading('Claim') || column_heading('Report') || column_heading('Item')
        || column_heading('Verification') || column_heading('Status')));
    for r in (
      select c.claim_id, c.report_id, i.item_summary, c.verification_method, c.claim_status
      from claim c join item_report i on i.report_id=c.report_id
      where c.claim_status='PENDING' or (c.claim_status='APPROVED' and i.current_status='CLAIMED')
      order by c.claim_date, c.claim_id fetch first 100 rows only
    ) loop
      l_count := l_count + 1;
      l_html := l_html || '<tr>' || cell(to_char(r.claim_id)) || cell(to_char(r.report_id)) || cell(r.item_summary)
        || cell(r.verification_method) || cell(r.claim_status) || '</tr>';
    end loop;
    if l_count=0 then l_html := l_html || '<tr><td class="t-Report-cell" colspan="5">No claims require action.</td></tr>'; end if;
    return l_html || table_end;
  end;

  function render_reference return clob is
    l_html clob := to_clob('<p>Monthly counts from Taiwan National Police Administration found-property notices.</p>')
      || table_start('Monthly Taiwan National Police Administration notices',
        column_heading('Pickup month') || column_heading('Notices with a valid pickup date'));
    l_count number := 0;
  begin
    for r in (
      select pickup_month, sum(notice_count) notices
      from npa_pickup_monthly group by pickup_month order by pickup_month desc fetch first 24 rows only
    ) loop
      l_count := l_count + 1;
      l_html := l_html || '<tr>' || cell(to_char(r.pickup_month,'YYYY-MM')) || cell(to_char(r.notices)) || '</tr>';
    end loop;
    if l_count=0 then l_html := l_html || '<tr><td class="t-Report-cell" colspan="2">No reference batch is loaded.</td></tr>'; end if;
    return l_html || table_end;
  end;

  procedure register_report(p_type in varchar2, p_category in number, p_location in number,
    p_summary in varchar2, p_id out number) is
  begin
    sp_register_item_report(actor_id(),p_type,p_category,p_location,p_summary,p_id);
  end;

  procedure submit_claim(p_report in number, p_method in varchar2, p_id out number) is
  begin
    sp_submit_claim(actor_id(),p_report,p_method,p_id);
  end;

  procedure review_claim(p_claim in number, p_decision in varchar2) is
    l_status varchar2(12);
  begin
    sp_record_claim_decision(actor_id('OFFICER'),p_claim,p_decision,l_status);
  end;

  procedure complete_handover(p_claim in number, p_code in varchar2, p_id out number) is
    l_code varchar2(32767) := p_code;
  begin
    sp_complete_handover(actor_id('OFFICER'),p_claim,l_code,p_id);
  end;
end;
/
show errors
set define on

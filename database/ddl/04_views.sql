-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create or replace view vw_open_found_items as
select r.report_id, r.category_id, c.category_name, r.location_id, l.building_name,
       l.zone_code, r.item_summary, r.report_date, r.current_status
from item_report r
join item_category c on c.category_id = r.category_id
join campus_location l on l.location_id = r.location_id
where r.report_type = 'FOUND' and r.current_status in ('OPEN','MATCHED')
with read only;

create or replace view vw_recovery_outcomes_summary as
select count(*) as total_reports,
       count(case when r.current_status = 'OPEN' then 1 end) as open_reports,
       count(case when r.report_type = 'FOUND' and r.current_status = 'OPEN' then 1 end) as found_awaiting_claims,
       count(h.handover_id) as verified_handovers,
       round(100 * count(h.handover_id) / nullif(count(case when r.report_type = 'FOUND' then 1 end), 0), 2) as recovery_rate_pct,
       round(avg((cast(h.handover_timestamp as date) - cast(r.report_date as date)) * 24), 2) as avg_recovery_hours
from item_report r
left join handover h on h.report_id = r.report_id
with read only;

create or replace view vw_monthly_category_trends as
select trunc(r.report_date,'MM') as report_month, r.category_id, c.category_name,
       count(*) as total_reports,
       count(case when r.report_type = 'FOUND' then 1 end) as found_reports,
       count(h.handover_id) as verified_handovers,
       round(100 * count(h.handover_id) / nullif(count(case when r.report_type = 'FOUND' then 1 end), 0), 2) as recovery_rate_pct
from item_report r
join item_category c on c.category_id = r.category_id
left join handover h on h.report_id = r.report_id
group by trunc(r.report_date,'MM'), r.category_id, c.category_name
with read only;

create or replace view vw_lf_categories as
select category_id, category_name from item_category with read only;

create or replace view vw_lf_locations as
select location_id, building_name, zone_code from campus_location with read only;

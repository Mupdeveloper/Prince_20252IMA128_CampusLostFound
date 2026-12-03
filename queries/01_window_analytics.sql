-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
set linesize 145 pagesize 35
show con_name

prompt Q1. Lost-property hotspots by campus building
with hotspots as (
  select l.building_name, count(*) as lost_reports
  from item_report r join campus_location l on l.location_id = r.location_id
  where r.report_type = 'LOST'
  group by l.building_name
)
select building_name, lost_reports, rank() over (order by lost_reports desc) as volume_rank,
       dense_rank() over (order by lost_reports desc) as dense_volume_rank
from hotspots order by volume_rank, building_name;

prompt Q2. Calendar month recovery rates by found-report cohort
with monthly as (
  select report_month, round(100 * sum(verified_handovers) / nullif(sum(found_reports), 0), 2) as pct
  from vw_monthly_category_trends group by report_month
), bounds as (
  select min(report_month) as first_month, max(report_month) as last_month from monthly
), months as (
  select add_months(first_month, level - 1) as report_month from bounds
  where first_month is not null
  connect by level <= months_between(last_month, first_month) + 1
)
select m.report_month, d.pct, lag(d.pct) over (order by m.report_month) as previous_pct,
       d.pct - lag(d.pct) over (order by m.report_month) as change_points
from months m left join monthly d on d.report_month = m.report_month
order by m.report_month;

prompt Q3. Cumulative verified handovers by category and report date
select r.category_id, r.report_id, r.report_date, h.handover_timestamp,
       sum(1) over (partition by r.category_id order by r.report_date, r.report_id
                    rows between unbounded preceding and current row) as running_handovers
from item_report r join handover h on h.report_id = r.report_id
order by r.category_id, r.report_date, r.report_id;

prompt Q4. Longest-pending claim by category
with ranked_claims as (
  select r.category_id, c.claim_id, c.report_id, c.claim_date,
         row_number() over (partition by r.category_id order by c.claim_date, c.claim_id) as rn
  from claim c join item_report r on r.report_id = c.report_id where c.claim_status = 'PENDING'
)
select category_id, claim_id, report_id, claim_date from ranked_claims where rn = 1 order by category_id;

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
-- Run after SQL*Loader replaces the staging batch.
whenever sqlerror exit failure rollback
set linesize 150 pagesize 40
show con_name
delete from npa_pickup_monthly;
insert into npa_pickup_monthly (pickup_month, agency_name, notice_count)
with typed as (
  select coalesce(trim(agency_name), 'Agency not provided') as agency,
         to_date(trim(both '''' from trim(pickup_raw)) default null on conversion error,
                 'FXYYYYMMDDHH24MI') as pickup_date
  from stg_npa_op1_reference
)
select trunc(pickup_date, 'MM'), agency, count(*)
from typed where pickup_date is not null
group by trunc(pickup_date, 'MM'), agency;
commit;
select s.staged_notices, a.aggregated_notices,
       s.staged_notices - a.aggregated_notices as invalid_dates, a.agency_month_groups
from (select count(*) as staged_notices from stg_npa_op1_reference) s
cross join (select nvl(sum(notice_count),0) as aggregated_notices, count(*) as agency_month_groups
            from npa_pickup_monthly) a;
select to_char(pickup_month,'YYYY-MM') as pickup_month, sum(notice_count) as notices
from npa_pickup_monthly group by pickup_month order by pickup_month;

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
-- Disposable synthetic rows. Run before temporal trigger installation.
insert into item_report(report_type,category_id,location_id,reported_by,item_summary,report_date)
with
  categories as (select category_id, row_number() over(order by category_id) as n from item_category),
  locations as (select location_id, row_number() over(order by location_id) as n from campus_location),
  nums as (select level as n from dual connect by level <= 9000)
select 'FOUND', c.category_id, l.location_id,
       (select min(actor_id) from system_actor where actor_role = 'STUDENT'),
       '[BENCH] ' || n.n || ' ' || rpad('synthetic ' ,160,'x'), timestamp '2026-09-01 09:00:00'
from nums n
join categories c on c.n = case when n.n <= 10 then 1 else 2 + mod(n.n,5) end
join locations l on l.n = 1 + mod(n.n,6);
commit;
exec dbms_stats.gather_table_stats(user,'ITEM_REPORT',cascade=>true)

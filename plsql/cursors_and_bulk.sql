-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
-- BULK COLLECT / FORALL is in database/dml/02_data_cleaning.sql, the executable loader.
set serveroutput on size unlimited
show con_name
declare
  cursor cur_unclaimed_aging_items is
    select r.report_id, c.category_name, l.building_name,
           trunc(cast(systimestamp at time zone 'Africa/Kigali' as date)) -
           trunc(r.report_date) as age_days
    from item_report r
    join item_category c on c.category_id = r.category_id
    join campus_location l on l.location_id = r.location_id
    where r.report_type = 'FOUND' and r.current_status = 'OPEN'
      and r.report_date < cast(systimestamp at time zone 'Africa/Kigali' as timestamp) - interval '30' day
    order by r.report_date, r.report_id;
  l_count number := 0;
begin
  for r in cur_unclaimed_aging_items loop
    l_count := l_count + 1;
    if l_count <= 20 then
      dbms_output.put_line(r.report_id || ' | ' || r.category_name || ' | ' ||
                           r.building_name || ' | ' || r.age_days || ' days');
    end if;
  end loop;
  dbms_output.put_line('Aging items: ' || l_count || ' (first 20 printed)');
end;
/

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set linesize 158 pagesize 60
show con_name
alter session set tracefile_identifier='&1';
delete from plan_table where statement_id = '&1';
explain plan set statement_id = '&1' for
select r.report_id, r.item_summary, c.category_name, l.building_name
from item_report r
join item_category c on c.category_id=r.category_id
join campus_location l on l.location_id=r.location_id
where r.category_id = 1 and r.location_id = 1 and r.current_status='OPEN';
select * from table(dbms_xplan.display('PLAN_TABLE','&1','BASIC +PREDICATE'));
alter session set sql_trace=true;
set serveroutput on
declare
  l_rows number := 0;
begin
  for n in 1 .. 600 loop
    for r in (
      select /* LF_BENCH_SEARCH */ r.report_id, r.item_summary, c.category_name, l.building_name
      from item_report r
      join item_category c on c.category_id=r.category_id
      join campus_location l on l.location_id=r.location_id
      where r.category_id = 1 and r.location_id = 1 and r.current_status='OPEN'
    ) loop
      l_rows := l_rows + 1;
    end loop;
  end loop;
  dbms_output.put_line('600 executions returned ' || l_rows || ' rows.');
end;
/
alter session set sql_trace=false;
set heading off feedback off pagesize 0
select value from v$diag_info where name='Default Trace File';

-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
set serveroutput on size unlimited
show con_name

-- Explicit identity insertion raises ORA-32795, so this auxiliary clone
-- verifies the equivalent PK behavior with a duplicate ordinary key.
create table lf_pk_test (id number constraint pk_lf_pk_test primary key using index tablespace lf_idx) tablespace lf_data;
insert into lf_pk_test values(1);
declare
  procedure expect(p_sql in varchar2, p_error in number) is
  begin
    execute immediate p_sql;
    raise_application_error(-20990, 'Expected an Oracle constraint error.');
  exception
    when others then
      if sqlcode <> p_error then raise; end if;
      dbms_output.put_line(sqlerrm);
  end;
begin
  expect('insert into lf_pk_test values(1)', -1);
  expect('insert into item_category(category_name) select category_name from item_category where rownum=1', -1);
  expect(q'[insert into item_report(report_type,category_id,location_id,reported_by,item_summary)
             select 'FOUND', -99, location_id, reported_by, 'Broken parent' from item_report where rownum=1]', -2291);
  expect(q'[insert into item_report(report_type,category_id,location_id,reported_by,item_summary)
             select 'BAD', category_id, location_id, reported_by, 'Broken type' from item_report where rownum=1]', -2290);
  expect(q'[update item_report set current_status = 'WRONG' where rownum=1]', -2290);
  expect('delete from item_category where category_id=(select min(category_id) from item_report)', -2292);
  dbms_output.put_line('PASS: PK, alternate uniqueness, FK, CHECK, and restricted parent delete');
end;
/
rollback;
drop table lf_pk_test purge;

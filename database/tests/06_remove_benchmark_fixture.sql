-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
whenever sqlerror exit failure rollback
delete from item_report where item_summary like '[BENCH] %';
commit;
exec dbms_stats.gather_table_stats(user,'ITEM_REPORT',cascade=>true)

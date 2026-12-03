-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
-- One-time installation of the independent reference data layer.
create table stg_npa_op1_reference (
  source_row varchar2(10) not null,
  agency_name varchar2(100 char),
  pickup_raw varchar2(50)
) tablespace lf_data;

create table npa_pickup_monthly (
  pickup_month date not null,
  agency_name varchar2(100 char) not null,
  notice_count number not null,
  constraint pk_npa_pickup_monthly primary key(pickup_month, agency_name) using index tablespace lf_idx,
  constraint ck_npa_pickup_notice_count check (notice_count > 0)
) tablespace lf_data;

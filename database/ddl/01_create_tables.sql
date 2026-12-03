-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create table item_category (
  category_id number generated always as identity,
  category_name varchar2(60) not null,
  description varchar2(240)
) tablespace lf_data;

create table campus_location (
  location_id number generated always as identity,
  building_name varchar2(80) not null,
  zone_code varchar2(16) not null,
  floor_detail varchar2(50)
) tablespace lf_data;

create table system_actor (
  actor_id number generated always as identity,
  actor_role varchar2(12) not null,
  department_code varchar2(24) not null,
  is_active char(1) default 'Y' not null
) tablespace lf_data;

create table item_report (
  report_id number generated always as identity,
  report_type varchar2(5) not null,
  category_id number not null,
  location_id number not null,
  reported_by number not null,
  item_summary varchar2(240) not null,
  report_date timestamp default localtimestamp not null,
  current_status varchar2(12) default 'OPEN' not null
) tablespace lf_data;

create table claim (
  claim_id number generated always as identity,
  report_id number not null,
  claimant_id number not null,
  claim_date timestamp default localtimestamp not null,
  verification_method varchar2(30) not null,
  claim_status varchar2(8) default 'PENDING' not null,
  reviewed_by number
) tablespace lf_data;

create table status_history (
  history_id number generated always as identity,
  report_id number not null,
  old_status varchar2(12),
  new_status varchar2(12) not null,
  changed_by number not null,
  changed_at timestamp default localtimestamp not null,
  change_reason varchar2(160) not null
) tablespace lf_data;

create table handover (
  handover_id number generated always as identity,
  claim_id number not null,
  report_id number not null,
  officer_id number not null,
  handover_timestamp timestamp default localtimestamp not null,
  verification_code varchar2(48) not null
) tablespace lf_data;

create table holidays (
  holiday_id number generated always as identity,
  holiday_date date not null,
  holiday_name varchar2(100) not null
) tablespace lf_data;

create table audit_log (
  audit_id number generated always as identity,
  audited_at timestamp with time zone default systimestamp not null,
  table_name varchar2(30) not null,
  dml_action varchar2(6) not null,
  decision varchar2(7) not null,
  db_username varchar2(128) not null,
  app_username varchar2(255),
  detail varchar2(240) not null
) tablespace lf_data;

create table stg_lost_found_raw (
  response_code varchar2(200),
  experience varchar2(200),
  category_code varchar2(200),
  zone_code varchar2(200),
  channel_code varchar2(200),
  recovery_band varchar2(200),
  claim_outcome varchar2(200),
  requested_feature varchar2(200)
) tablespace lf_data;

create table stg_lost_found_clean (
  response_code varchar2(24) not null,
  experience varchar2(12) not null,
  category_code varchar2(20) not null,
  zone_code varchar2(16) not null,
  channel_code varchar2(20) not null,
  recovery_band varchar2(20) not null,
  claim_outcome varchar2(12) not null,
  requested_feature varchar2(20) not null
) tablespace lf_data;

create table etl_reject (
  reject_id number generated always as identity,
  source_row varchar2(24),
  reason varchar2(100) not null
) tablespace lf_data;

create table survey_response (
  response_id number generated always as identity,
  response_code varchar2(24) not null,
  experience varchar2(12) not null,
  category_id number not null,
  location_id number not null,
  channel_code varchar2(20) not null,
  recovery_band varchar2(20) not null,
  claim_outcome varchar2(12) not null,
  requested_feature varchar2(20) not null
) tablespace lf_data;

create table apex_actor_account (
  app_username varchar2(255),
  actor_id number not null
) tablespace lf_data;

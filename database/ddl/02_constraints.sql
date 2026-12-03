-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
alter table item_category add constraint pk_item_category primary key (category_id) using index tablespace lf_idx;
alter table item_category add constraint uq_item_category_name unique (category_name) using index tablespace lf_idx;
alter table campus_location add constraint pk_campus_location primary key (location_id) using index tablespace lf_idx;
alter table campus_location add constraint uq_campus_location_zone unique (zone_code) using index tablespace lf_idx;
alter table system_actor add constraint pk_system_actor primary key (actor_id) using index tablespace lf_idx;
alter table system_actor add constraint ck_system_actor_role check (actor_role in ('STUDENT','STAFF','OFFICER','SUPERVISOR','ADMIN'));
alter table system_actor add constraint ck_system_actor_active check (is_active in ('Y','N'));

alter table item_report add constraint pk_item_report primary key (report_id) using index tablespace lf_idx;
alter table item_report add constraint fk_report_category foreign key (category_id) references item_category (category_id);
alter table item_report add constraint fk_report_location foreign key (location_id) references campus_location (location_id);
alter table item_report add constraint fk_report_actor foreign key (reported_by) references system_actor (actor_id);
alter table item_report add constraint ck_item_report_type check (report_type in ('LOST','FOUND'));
alter table item_report add constraint ck_item_report_status check (current_status in ('OPEN','MATCHED','CLAIMED','HANDED_OVER','CLOSED'));

alter table claim add constraint pk_claim primary key (claim_id) using index tablespace lf_idx;
alter table claim add constraint uq_claim_id_report unique (claim_id, report_id) using index tablespace lf_idx;
alter table claim add constraint fk_claim_report foreign key (report_id) references item_report (report_id);
alter table claim add constraint fk_claim_claimant foreign key (claimant_id) references system_actor (actor_id);
alter table claim add constraint fk_claim_reviewer foreign key (reviewed_by) references system_actor (actor_id);
alter table claim add constraint ck_claim_status check (claim_status in ('PENDING','APPROVED','REJECTED'));
alter table claim add constraint ck_claim_method check (verification_method in ('DESCRIPTION','PROOF_OF_PURCHASE','OFFICER_CHECK'));
alter table claim add constraint ck_claim_review_state check (
  (claim_status = 'PENDING' and reviewed_by is null) or
  (claim_status in ('APPROVED','REJECTED') and reviewed_by is not null)
);

alter table status_history add constraint pk_status_history primary key (history_id) using index tablespace lf_idx;
alter table status_history add constraint fk_history_report foreign key (report_id) references item_report (report_id);
alter table status_history add constraint fk_history_actor foreign key (changed_by) references system_actor (actor_id);
alter table status_history add constraint ck_history_old check (old_status in ('OPEN','MATCHED','CLAIMED','HANDED_OVER','CLOSED'));
alter table status_history add constraint ck_history_new check (new_status in ('OPEN','MATCHED','CLAIMED','HANDED_OVER','CLOSED'));

alter table handover add constraint pk_handover primary key (handover_id) using index tablespace lf_idx;
alter table handover add constraint uq_handover_claim unique (claim_id) using index tablespace lf_idx;
alter table handover add constraint uq_handover_report unique (report_id) using index tablespace lf_idx;
alter table handover add constraint fk_handover_claim_report foreign key (claim_id, report_id) references claim (claim_id, report_id);
alter table handover add constraint fk_handover_report foreign key (report_id) references item_report (report_id);
alter table handover add constraint fk_handover_officer foreign key (officer_id) references system_actor (actor_id);

alter table holidays add constraint pk_holidays primary key (holiday_id) using index tablespace lf_idx;
alter table holidays add constraint uq_holidays_date unique (holiday_date) using index tablespace lf_idx;
alter table holidays add constraint ck_holidays_day check (holiday_date = trunc(holiday_date));
alter table audit_log add constraint pk_audit_log primary key (audit_id) using index tablespace lf_idx;
alter table audit_log add constraint ck_audit_decision check (decision in ('ALLOWED','DENIED'));
alter table audit_log add constraint ck_audit_action check (dml_action in ('INSERT','UPDATE','DELETE'));
alter table stg_lost_found_clean add constraint pk_stg_lost_found_clean primary key (response_code) using index tablespace lf_idx;
alter table etl_reject add constraint pk_etl_reject primary key (reject_id) using index tablespace lf_idx;
alter table survey_response add constraint pk_survey_response primary key (response_id) using index tablespace lf_idx;
alter table survey_response add constraint uq_survey_response_code unique (response_code) using index tablespace lf_idx;
alter table survey_response add constraint fk_survey_category foreign key (category_id) references item_category (category_id);
alter table survey_response add constraint fk_survey_location foreign key (location_id) references campus_location (location_id);
alter table apex_actor_account add constraint pk_apex_actor_account primary key (app_username) using index tablespace lf_idx;
alter table apex_actor_account add constraint uq_apex_actor_account_id unique (actor_id) using index tablespace lf_idx;
alter table apex_actor_account add constraint fk_apex_account_actor foreign key (actor_id) references system_actor (actor_id);
alter table apex_actor_account add constraint ck_apex_account_upper check (app_username = upper(app_username));

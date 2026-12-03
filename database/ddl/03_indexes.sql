-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
create index ix_report_search on item_report(category_id, location_id, current_status) tablespace lf_idx;
create index ix_report_location on item_report(location_id) tablespace lf_idx;
create index ix_report_actor on item_report(reported_by) tablespace lf_idx;
create index ix_claim_report on claim(report_id) tablespace lf_idx;
create index ix_claim_claimant on claim(claimant_id) tablespace lf_idx;
create index ix_claim_reviewer on claim(reviewed_by) tablespace lf_idx;
create unique index ux_claim_approved on claim(case when claim_status = 'APPROVED' then report_id end) tablespace lf_idx;
create index ix_history_report on status_history(report_id, changed_at) tablespace lf_idx;
create index ix_history_actor on status_history(changed_by) tablespace lf_idx;
create index ix_handover_claim_report on handover(claim_id, report_id) tablespace lf_idx;
create index ix_handover_officer on handover(officer_id) tablespace lf_idx;
create index ix_survey_category on survey_response(category_id) tablespace lf_idx;
create index ix_survey_location on survey_response(location_id) tablespace lf_idx;

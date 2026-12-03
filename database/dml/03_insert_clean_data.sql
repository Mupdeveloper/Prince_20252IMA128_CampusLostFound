-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
-- Idempotent lookup and survey import. Report transactions come from workflow, not survey answers.
merge into item_category t
using (
  select 'Cards' label from dual union all select 'Keys' from dual union all
  select 'Books' from dual union all select 'Bags' from dual union all
  select 'Electronics' from dual union all select 'Other' from dual
) s on (t.category_name = s.label)
when not matched then insert (category_name) values (s.label);

merge into campus_location t
using (
  select 'LIB' zone, 'Library' building from dual union all
  select 'ADMIN','Administration' from dual union all select 'LAB','Computer Lab' from dual union all
  select 'CAF','Cafeteria' from dual union all select 'SPORT','Sports Centre' from dual union all
  select 'OTHER','Other campus location' from dual
) s on (t.zone_code = s.zone)
when not matched then insert (zone_code, building_name) values (s.zone, s.building);

merge into survey_response t
using (
  select s.*, c.category_id, l.location_id
  from stg_lost_found_clean s
  join item_category c on upper(c.category_name) = s.category_code
  join campus_location l on l.zone_code = s.zone_code
) s on (t.response_code = s.response_code)
when matched then update set
  t.experience = s.experience, t.category_id = s.category_id, t.location_id = s.location_id,
  t.channel_code = s.channel_code, t.recovery_band = s.recovery_band,
  t.claim_outcome = s.claim_outcome, t.requested_feature = s.requested_feature
when not matched then insert (
  response_code, experience, category_id, location_id, channel_code,
  recovery_band, claim_outcome, requested_feature
) values (
  s.response_code, s.experience, s.category_id, s.location_id, s.channel_code,
  s.recovery_band, s.claim_outcome, s.requested_feature
);
commit;
select count(*) as stored_survey_rows from survey_response;

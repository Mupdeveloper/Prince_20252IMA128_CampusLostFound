# Phase IV · Data dictionary

Open the [editable ERD](phase4_erd.drawio) or the [PNG](phase4_erd.png). Base tables use LF_DATA and named primary/unique indexes and supporting foreign-key indexes use LF_IDX.

| Entity | Key fields and meaning |
|---|---|
| ITEM_CATEGORY | Identity `category_id`; unique `category_name`; optional description. |
| CAMPUS_LOCATION | Identity `location_id`; unique `zone_code`; building and optional floor detail. |
| SYSTEM_ACTOR | Identity `actor_id`; STUDENT, STAFF, OFFICER, SUPERVISOR or ADMIN role; department code and active flag. |
| ITEM_REPORT | Identity `report_id`; LOST or FOUND; category, location and reporter FKs; public summary; timestamp and current status. |
| CLAIM | Identity `claim_id`; report and claimant FKs; timestamp, verification method, status and optional reviewer FK. At most one approved claim per report. |
| STATUS_HISTORY | Identity `history_id`; report and actor FKs; old/new status, time and reason. Row history rolls back with the status change. |
| HANDOVER | Identity `handover_id`; unique claim and report links; composite FK to the claim/report pair; officer FK, timestamp and code. |
| HOLIDAYS | Identity `holiday_id`; unique midnight date and holiday name. Maintain approved campus closure dates here. |
| AUDIT_LOG | Identity `audit_id`; time with zone, protected table, DML operation, decision, database and APEX accounts, and detail. |
| APEX_ACTOR_ACCOUNT | Uppercase APEX username PK and a unique actor FK. Maps authenticated logins to application roles. |
| STG_LOST_FOUND_RAW | Eight VARCHAR2 columns from the campus survey control file. One import batch. |
| STG_LOST_FOUND_CLEAN | Normalized valid survey answers keyed by an anonymous response code. |
| ETL_REJECT | Identity `reject_id`; staged row reference and rejection reason. |
| SURVEY_RESPONSE | Identity `response_id`; unique anonymous code, category and location FKs, and closed-choice answers. |
| STG_NPA_OP1_REFERENCE | Source ordinal, public top-level agency and raw pickup datetime. |
| NPA_PICKUP_MONTHLY | Composite PK on pickup month and agency, and a positive notice count. |

Each report references one category, location and reporter. Each claim or history record references one report. A report and an approved claim can each have zero or one handover. The composite claim FK verifies that both handover references identify the same report. Oracle’s default foreign-key action restricts parent deletion while dependent records exist.

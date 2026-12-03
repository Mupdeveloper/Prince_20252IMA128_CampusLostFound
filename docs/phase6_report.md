# Campus Lost and Found Management System

**Phase VI technical report**  
Mukunzi Prince · Student ID 20252IMA128 · Group B (Tuesday)  
AUCA · INSY 8311 Database Development with PL/SQL

Verification ran on Oracle Database 21c Express Edition in `B_20252IMA128_PRINCE_LF_DB`. The repository includes the Oracle output, TKPROF reports, editable diagrams, and the steps used to reproduce the results.

## Q1. Architecture and schema design

The CDB ran in ARCHIVELOG mode. The project PDB opened READ WRITE and saved its open state. LF_DATA holds tables, LF_IDX holds indexes, and LF_TEMP is the project schema's temporary tablespace. PRINCE_ADMIN has DBA inside the PDB. The SQL verification confirmed XDB HTTPS port 5502. EM Express authentication remains unverified because the runtime closed the TLS handshake.

![Seven domain entities and two governance tables.](design/phase4_erd.png)

The seven domain entities separate classifications, locations, actors, reports, claims, status events and handovers. Each entity stores facts about one key. One approved claim is allowed per report. The handover's composite FK checks that the approved claim and handover refer to the same report. Oracle foreign keys restrict deletion of parents with active dependents.

## Q2. Staging, cleaning and integrity

The supplied `NPA_OP1.csv` records found-property notices from Taiwanese police agencies. It has no campus survey questions. The adapter passed through the top-level agency and pickup datetime with a generated ordinal. Oracle staged 88,835 notices and aggregated 88,831 across 211 agency/month groups. Four dates failed validation. A parseable October 2102 notice remains visible as a date-quality outlier. Identifiers, place descriptions and announcement text stay outside APEX.

A separate 322-row demonstration file verified campus survey ETL. It produced 320 valid synthetic answers and two rejects, one duplicate code and one invalid category. Survey answers use the survey fact table. Campus transaction demos use fictional reports and actors. A field survey still needs to be collected for campus findings.

| Test | Verified Oracle result |
|---|---|
| Duplicate ordinary PK in test table | ORA-00001 |
| Duplicate category | ORA-00001 |
| Unknown report category FK | ORA-02291 |
| Invalid report type and invalid status | ORA-02290 |
| Delete a category used by a report | ORA-02292 |

The base domain PKs are generated-always identities. An explicit identity insert would raise ORA-32795 before the duplicate-key check, so the PK proof uses a disposable table.

## Q3. PL/SQL modularization and bulk operations

Four standalone procedures provide IN, OUT, and IN OUT parameters. They delegate to `PKG_LOST_FOUND_MGMT`. The private `pr_assert_valid_actor_and_state` checks the caller's mapped actor and status transition. The package locks the report before related claims and uses savepoints to undo failed operations. The test proved reporter-only authorization is rejected for approval, a pending claim cannot be handed over, and the approved claim can complete a verified handover.

Four functions measure status counts, legal transitions, recovery hours and location recovery percentage. The aging cursor returned five open found reports older than 30 days in the demo. The loader fetches up to 100 staging rows per BULK COLLECT and applies FORALL SAVE EXCEPTIONS to insert them in batches. That reduces SQL-to-PL/SQL handoffs and lets a duplicate be logged while its valid peers are kept. The batch test measured accepted rows and rejection outcomes.

~~~sql
fetch c_raw bulk collect into l_batch limit 100;
forall i in 1 .. l_valid.count save exceptions
  insert into stg_lost_found_clean values (...);
~~~

## Q4. Business intelligence and window SQL

The 36-report demo produced 18 open reports, nine found items awaiting claims, nine verified handovers, a 33.33% recovery rate and a 48-hour average turnaround. Recovery rate is verified handovers divided by found reports. The KPIs use Oracle read-only views.

- RANK and DENSE_RANK shared first place across Administration, Cafeteria and Other campus location, each with three lost reports.
- LAG measured September, October and November cohort recovery at 25.00%, 41.67% and 27.27%. October rose 16.67 percentage points. November fell 14.40 points.
- SUM OVER accumulated verified handovers by category and original report date. ROW_NUMBER selected the oldest pending claim in each category with an ID tie-breaker.

The demo metrics describe fictional campus operations. The Source data page uses the independent NPA aggregation. APEX App Builder exported six project pages and a second install restored all six under the restricted LF_APEX schema.

![Live Oracle APEX overview, signed in as the demo officer.](../screenshots/phase5/01_apex_dashboard.png){width=94%}

## Q5. Trigger architecture and mutating tables

The status-history row trigger reads :OLD and :NEW and writes the event to STATUS_HISTORY. It does not query ITEM_REPORT while rows are mutating. The ITEM_REPORT compound trigger checks the temporal rule once in BEFORE STATEMENT. Two statement triggers apply the same guard to CLAIM and HANDOVER. The status history and audit tables enforce append-only updates with dedicated triggers. The Oracle compilation check reported six valid project triggers. An isolated Sunday replay completed the end-to-end workflow and recorded three role-attributed history rows. The replay rolled back its workflow rows. The live Kigali date policy was restored and its dependent triggers recompiled.

~~~sql
after update of current_status on item_report
for each row
-- Old and new values come from the changed row.
-- Actor and reason come from the package's update context.
~~~

## Q6. Autonomous audit and least privilege

On Monday, the three live protected statements raised ORA-20001. The caller then ran ROLLBACK. Three DENIED rows persisted in AUDIT_LOG, one for each protected table, because `sp_log_audit` commits in an autonomous transaction. An ALLOWED row attests to a policy decision on a statement attempt. It can survive a later rollback.

![Oracle SQL*Plus excerpt showing the calendar test and rollback evidence.](../screenshots/phase6/01_temporal_and_autonomous_audit.png){width=93%}

The search sends category, location and keyword as bound data. The sort key maps through an allowlist before passing the identifier to `DBMS_ASSERT.SIMPLE_SQL_NAME`. LF_APEX has EXECUTE on the application API and SELECT on two lookup views. The verification reported no DBA grant or direct access to protected tables for that runtime schema. The API binds rights to each authenticated APEX account's active actor record.

## Q7. Calendar verification

The matrix evaluated Monday through Friday, a public holiday Saturday, a Sunday and an ordinary Saturday. It used a December reference date and a January holiday to test year rollover. The live trigger evaluates the Kigali date and denies any tracked public holiday. The worked example uses a test-only holiday row and rolls it back.

| Check | Result |
|---|---|
| Mon 6 Jan to Fri 10 Jan 2098 | Five DENIED outcomes |
| Sat 4 Jan 2098, tracked holiday | DENIED through upcoming-month branch |
| Sun 5 Jan and Sat 11 Jan 2098 | ALLOWED |
| Live Monday, 30 Nov 2026 | ORA-20001 for ITEM_REPORT, CLAIM and HANDOVER |

## Q8. Indexing and TKPROF

The disposable benchmark added 9,000 synthetic reports. Each workload performed the same three-table query 600 times and returned 1,200 rows. Oracle shifted ITEM_REPORT from TABLE ACCESS FULL to INDEX RANGE SCAN on IX_REPORT_SEARCH with indexed ROWID lookup. The fixture was removed before the final application data remained in the database.

| Phase | Calls each | TX1 CPU / elapsed s | TX2 CPU / elapsed s | TX1 / TX2 disk blocks | TX1 / TX2 query blocks |
|---|---:|---:|---:|---:|---:|
| Parse | 1 | 0.00 / 0.00 | 0.00 / 0.00 | 0 / 0 | 0 / 0 |
| Execute | 600 | 0.00 / 0.00 | 0.00 / 0.00 | 0 / 0 | 0 / 0 |
| Fetch | 600 | 0.14 / 0.13 | 0.00 / 0.00 | 0 / 0 | 192,000 / 4,200 |
| Total | 1,201 | 0.15 / 0.14 | 0.00 / 0.00 | 0 / 0 | 192,000 / 4,200 |

Logical reads fell 97.8%. Both runs had zero physical reads in this cache state. TKPROF displays hundredths of a second, so the indexed timings are below its printed precision. The two matching search workloads isolate the index effect.

## Evidence locations

| Topic | Files in the repository |
|---|---|
| PDB and archive configuration | `evidence/phase3_provisioning.txt`, `screenshots/phase3/` |
| Survey and reference import, constraints, plans | `evidence/phase4_*.txt`, `screenshots/phase4/` |
| PL/SQL, analytical queries and APEX | `evidence/phase5_*.txt`, `screenshots/phase5/` |
| Temporal policy, audit and permissions | `evidence/phase6_*.txt`, `screenshots/phase6/` |
| Search runtime metrics | `trace/tx1_tkprof.txt` and `trace/tx2_tkprof.txt` |


## References

- AUCA, INSY 8311. *Campus Lost and Found Management System, Capstone Project Master Execution Guide (Phases I–VI)*. Course document supplied with the project.
- Oracle Corporation. *Oracle APEX 24.2 Documentation*. <https://docs.oracle.com/en/database/oracle/apex/24.2/>
- Oracle Corporation. *Oracle Database 21c PL/SQL Language Reference*. <https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/>

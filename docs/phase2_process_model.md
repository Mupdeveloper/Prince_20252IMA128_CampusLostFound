# Phase II · Business process model

The process uses four BPMN swimlanes. The [editable model](design/phase2_business_process.drawio) and [PNG](design/phase2_business_process.png) cover report submission, ownership review, temporal enforcement, and handover.

| BPMN lane | Task or decision | Database reads and writes |
|---|---|---|
| Student and staff | File a lost or found report | Reads `ITEM_CATEGORY`, `CAMPUS_LOCATION`, `SYSTEM_ACTOR`. Writes `ITEM_REPORT`. |
| Student and staff | Search the found-item catalog | Reads `VW_OPEN_FOUND_ITEMS`. Filters by category and location. |
| Student and staff | Request ownership verification | Reads `ITEM_REPORT` and `SYSTEM_ACTOR`. Writes a pending `CLAIM` and may move the report to MATCHED. |
| Officer | Decide whether evidence verifies ownership | Reads the pending `CLAIM` and associated `ITEM_REPORT`. Writes the decision and reviewer. An approval moves the report to CLAIMED. |
| Student and officer | Receive item and confirm handover | Officer records the verified `HANDOVER`. The procedure moves the report to HANDED_OVER. |
| Oracle PL/SQL | Decide whether protected DML can run | Reads `HOLIDAYS`. Logs allowed or denied attempts in `AUDIT_LOG`. A denial raises ORA-20001. |
| Oracle PL/SQL | Record valid transitions | Writes old and new state, actor, reason and time to `STATUS_HISTORY` in the caller’s transaction. |
| Supervisor / APEX | Review recovery and audit indicators | Reads reporting views over `ITEM_REPORT` and `HANDOVER`, and authorized audit aggregates. |

The temporal decision applies to every INSERT, UPDATE and DELETE on `ITEM_REPORT`, `CLAIM`, and `HANDOVER`. A claim rejection ends that claim path. The report can accept another claim while it is MATCHED. A verified handover requires an approved claim for the same report.

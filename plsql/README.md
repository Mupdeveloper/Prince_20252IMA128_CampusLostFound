# PL/SQL modules

Run `database/install_workflow.sql` from the `database` directory after schema and survey lookups. The four standalone procedures delegate to `PKG_LOST_FOUND_MGMT`. The package locks the report before related claim rows so claim, approval and handover changes serialize per item. The caller decides whether to commit. Savepoints roll back partially completed operations.

| Report state | Valid next state |
|---|---|
| OPEN | MATCHED or CLOSED |
| MATCHED | CLAIMED or CLOSED |
| CLAIMED | HANDED_OVER |
| HANDED_OVER | CLOSED |
| CLOSED | Terminal |

Submitting a claim on an OPEN found report marks it MATCHED. Approval marks the report CLAIMED and rejects competing pending claims. A verified handover requires the approved claim. The optional close operation rejects any pending claims before closing the report.

`cursors_and_bulk.sql` uses an explicit cursor for found items aging past 30 days. `database/dml/02_data_cleaning.sql` contains the executable bulk staging routine. It reads 100 rows at a time and uses FORALL SAVE EXCEPTIONS for the batch insert.

Install triggers using `database/install_security.sql` only after the initial demo or operational import is complete. The audit log records temporal rule decisions per attempted statement and is autonomous. Status history records successful state changes inside the caller’s transaction.

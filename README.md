 Campus Lost and Found Management System

Mukunzi Prince · 20252IMA128 · Group B (Tuesday) · AUCA INSY 8311

An Oracle Database 21c XE and Oracle APEX 24.2 project for campus item reporting, found-item search, ownership review, verified handovers, and recovery analytics.

 Start here

1. Open the [beginner build guide PDF](docs/build_guide.pdf) for installation, APEX and GitHub steps. Use the [Markdown copy](docs/build_guide.md) to copy commands directly.
2. Open [the proposal](docs/phase1_proposal.md), [process model](docs/phase2_process_model.md), and [data dictionary](docs/design/phase4_data_dictionary.md) for the design.
3. Review [the final report](docs/phase6_report.pdf), [Oracle execution evidence](evidence), and [TKPROF output](trace) for the results.

| Area | Contents |
|---|---|
| `database/` | PDB, schema, staging, ETL, verification, and benchmarking |
| `plsql/` and `queries/` | PL/SQL workflow, temporal policy, and analytical SQL |
| `apex/` | Restricted parsing schema, APEX API, workspace setup, and app files |
| `data/` | Loader control files and a synthetic 320-response campus fixture |
| `screenshots/` | Visual evidence organized by phase |

The attached `NPA_OP1.csv` contains 88,835 Taiwanese found-property notices. Run the adapter with your original file to populate the separate reference-data page. The anonymous campus survey remains a separate data collection activity. The included survey fixture and campus transactions are fictional.

The database enforces Kigali-time write restrictions. Campus workflow DML is allowed on non-holiday Saturdays and Sundays. Catalog and dashboard reads remain available throughout the week.

## Index benchmark

I ran the same report lookup 600 times before and after creating
`IX_REPORT_SEARCH`. Both runs returned 1,200 rows.

| Measure | Before indexing | After indexing |
|---|---:|---:|
| `ITEM_REPORT` access path | Full table scan | Index range scan on `IX_REPORT_SEARCH` |
| Consistent reads (`query` in TKPROF) | 192,000 | 4,200 |
| Physical reads | 0 | 0 |
| Total elapsed SQL time | 0.40 s | 0.01 s |

The index reduced consistent reads by 97.8% in this benchmark.

[Before-index TKPROF](trace/tx1_windows_tkprof.txt) · [After-index TKPROF](trace/tx2_windows_tkprof.txt)s


## Project documentation and demo evidence

- [Project proposal](docs/proposal/)
- [Business process diagram](docs/business_process/)
- [Dataset source, license, and quality checks](data/dataset_card.md)
- [Research log](docs/research/research_log.md)
- [Database normalization](docs/design/normalization.md), [ERD](docs/design/erd.png), and [data dictionary](docs/design/data_dictionary.md)
- [Data pipeline diagram](docs/pipeline/data_pipeline.png)
- [APEX setup and live app screenshots](innovation/README.md)
- [Oracle audit evidence for denied updates](tests/phase7_audit_evidence.txt)

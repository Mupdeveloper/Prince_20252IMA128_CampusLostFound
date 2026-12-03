# Data inputs

## Anonymous campus survey

`survey_demo.csv` contains 320 valid synthetic answers plus one duplicate and one invalid category. Use `survey.ctl` with `SKIP=1`. The loader replaces raw staging. The cleaning script logs duplicate response codes and invalid values. The final merge adds or updates permanent survey responses by code. On a real deployment, start with an empty survey table or dedicated schema so test responses stay outside the field survey.

| Column | Accepted values |
|---|---|
| response_code | Arbitrary anonymous 1–24 character code made from A–Z, digits and hyphens |
| experience | LOST, FOUND, BOTH, NEITHER |
| category_code | CARDS, KEYS, BOOKS, BAGS, ELECTRONICS, OTHER |
| zone_code | LIB, ADMIN, LAB, CAF, SPORT, OTHER |
| channel_code | CHAT, NOTICEBOARD, OFFICE, NONE, OTHER |
| recovery_band | UNDER_24H, ONE_TO_SEVEN_DAYS, OVER_SEVEN_DAYS, UNRECOVERED, NA |
| claim_outcome | RESOLVED, UNRESOLVED, NA |
| requested_feature | SEARCH, ALERTS, CLAIM_TRACKING, DASHBOARD, OTHER |

Campus survey answers populate `SURVEY_RESPONSE`. Live reports, claims and handovers come from authenticated campus users, or from the explicitly fictional seed on an isolated demonstration.

## Supplied NPA_OP1.csv

The adapter expects UTF-8 CSV with `OP_AC_RCNO,OP_AC_UNIT_NM1,OP_AC_UNIT_NM2,OP_AC_UNIT_NM3,OP_PU_DATE,OP_PU_PLACE,OP_AN_CONTENT`. It uses the record identifier transiently for duplicate detection, keeps the agency and pickup datetime, and writes a generated row ordinal. Agency subgroup fields, locations, descriptions and identifiers stay outside the output CSV and APEX display.

Run `python3 scripts/prepare_npa_reference.py /path/to/NPA_OP1.csv npa_reference.csv`. Load the output with `npa_reference.ctl`, then run `database/dml/05_refresh_npa_reference.sql`. The APEX Source data page displays counts by pickup month. The validated batch includes a parseable October 2102 record. Treat it as a source-quality outlier.

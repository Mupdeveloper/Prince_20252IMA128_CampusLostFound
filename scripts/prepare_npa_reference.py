"""Project-specific adapter for the seven-column NPA found-property source."""
import argparse
import csv
from datetime import datetime
from pathlib import Path

FIELDS = (
    "OP_AC_RCNO", "OP_AC_UNIT_NM1", "OP_AC_UNIT_NM2", "OP_AC_UNIT_NM3",
    "OP_PU_DATE", "OP_PU_PLACE", "OP_AN_CONTENT",
)


def prepare(source, target):
    source_rows = accepted = duplicates = invalid_dates = missing_agencies = 0
    record_ids = set()
    with source.open(encoding="utf-8-sig", newline="") as input_file:
        rows = csv.DictReader(input_file, strict=True)
        if tuple(rows.fieldnames or ()) != FIELDS:
            raise ValueError("Expected the seven NPA_OP1 fields in the documented order.")
        with target.open("w", encoding="utf-8", newline="") as output_file:
            writer = csv.writer(output_file, lineterminator="\n")
            writer.writerow(("source_row", "agency_name", "pickup_raw"))
            for source_rows, row in enumerate(rows, start=1):
                if None in row or any(value is None for value in row.values()):
                    raise ValueError(f"Unexpected column count at record {source_rows}")
                record_id = row["OP_AC_RCNO"].strip()
                if record_id and record_id in record_ids:
                    duplicates += 1
                    continue
                if record_id:
                    record_ids.add(record_id)
                agency = " ".join(row["OP_AC_UNIT_NM1"].split())
                raw_date = row["OP_PU_DATE"].strip()
                missing_agencies += not agency
                try:
                    digits = raw_date.strip("'")
                    if len(digits) != 12 or not digits.isascii() or not digits.isdecimal():
                        raise ValueError
                    datetime.strptime(digits, "%Y%m%d%H%M")
                    accepted += 1
                except ValueError:
                    invalid_dates += 1
                writer.writerow((source_rows, agency, raw_date))
    print(f"Source rows: {source_rows:,}")
    print(f"Duplicate notice identifiers omitted: {duplicates:,}")
    print(f"Staged rows: {source_rows - duplicates:,}")
    print(f"Rows with valid pickup datetimes: {accepted:,}")
    print(f"Rows with invalid pickup datetimes: {invalid_dates:,}")
    print(f"Rows with no top-level agency: {missing_agencies:,}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("target", type=Path)
    args = parser.parse_args()
    if args.source.resolve() == args.target.resolve():
        parser.error("Choose a different output path.")
    prepare(args.source, args.target)

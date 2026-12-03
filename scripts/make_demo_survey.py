"""Create the synthetic closed-choice survey fixture shipped with this project."""
import csv
from pathlib import Path
from random import Random

HEADERS = (
    "response_code", "experience", "category_code", "zone_code", "channel_code",
    "recovery_band", "claim_outcome", "requested_feature",
)
CHOICES = (
    ("LOST", "FOUND", "BOTH", "NEITHER"),
    ("CARDS", "KEYS", "BOOKS", "BAGS", "ELECTRONICS", "OTHER"),
    ("LIB", "ADMIN", "LAB", "CAF", "SPORT", "OTHER"),
    ("CHAT", "NOTICEBOARD", "OFFICE", "NONE", "OTHER"),
    ("UNDER_24H", "ONE_TO_SEVEN_DAYS", "OVER_SEVEN_DAYS", "UNRECOVERED", "NA"),
    ("RESOLVED", "UNRESOLVED", "NA"),
    ("SEARCH", "ALERTS", "CLAIM_TRACKING", "DASHBOARD", "OTHER"),
)

if __name__ == "__main__":
    rng = Random(8311)
    rows = [[f"DEMO-{i:04d}", *(rng.choice(values) for values in CHOICES)] for i in range(1, 321)]
    rows[0][2] = " cards "
    duplicate = rows[0].copy()
    invalid = ["DEMO-INVALID", "LOST", "UNKNOWN", "LIB", "CHAT", "NA", "NA", "SEARCH"]
    target = Path(__file__).resolve().parents[1] / "data" / "survey_demo.csv"
    with target.open("w", newline="", encoding="utf-8") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(HEADERS)
        writer.writerows([*rows, duplicate, invalid])

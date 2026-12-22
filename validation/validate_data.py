#!/usr/bin/env python3
"""Validate the synthetic SWYNEX Task 1 practice dataset."""

import argparse
import csv
import sys
from pathlib import Path

EXPECTED_FIELDS = [
    "run_id",
    "stage",
    "status",
    "duration_seconds",
    "version",
]


def validate_csv(file_path):
    path = Path(file_path)

    if not path.is_file():
        return False, f"Input file does not exist: {path}"

    try:
        with path.open("r", newline="", encoding="utf-8-sig") as file:
            reader = csv.DictReader(file)

            if reader.fieldnames is None:
                return False, "Input file is empty or has no header."

            if reader.fieldnames != EXPECTED_FIELDS:
                return False, (
                    f"Invalid CSV headers. Expected: {EXPECTED_FIELDS}; "
                    f"Observed: {reader.fieldnames}"
                )

            records = list(reader)

            if not records:
                return False, "Input contains no data records."

            for row_number, row in enumerate(records, start=2):
                for field in EXPECTED_FIELDS:
                    value = row.get(field)

                    if value is None or not value.strip():
                        return False, (
                            f"Missing value in '{field}' at row {row_number}."
                        )

                try:
                    duration = int(row["duration_seconds"])
                except ValueError:
                    return False, (f"Invalid integer duration at row {row_number}.")

                if duration < 0:
                    return False, (f"Negative duration at row {row_number}: {duration}")

            return True, (f"Validation successful. Records checked: {len(records)}")

    except (OSError, UnicodeError, csv.Error) as error:
        return False, f"Unable to read CSV: {error}"


def main():
    parser = argparse.ArgumentParser(description="Validate SWYNEX Task 1 practice CSV.")
    parser.add_argument("input_file", help="Path to the input CSV file")
    args = parser.parse_args()

    passed, message = validate_csv(args.input_file)

    print(f"RESULT: {'PASS' if passed else 'FAIL'}")
    print(message)

    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())

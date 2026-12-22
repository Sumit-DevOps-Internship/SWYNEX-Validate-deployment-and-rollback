"""Tests for the SWYNEX simulated delivery pipeline validator."""

from validation.validate_data import validate_csv


def test_normal_practice_data():
    """The supplied 24-record dataset should pass validation."""
    passed, message = validate_csv("data/input/practice-data.csv")

    assert passed is True
    assert "Records checked: 24" in message


def test_empty_input(tmp_path):
    """An empty CSV should be rejected."""
    empty_file = tmp_path / "empty.csv"
    empty_file.write_text("", encoding="utf-8")

    passed, message = validate_csv(empty_file)

    assert passed is False
    assert "empty or has no header" in message


def test_negative_duration(tmp_path):
    """A negative duration should be rejected."""
    invalid_file = tmp_path / "invalid-duration.csv"
    invalid_file.write_text(
        "run_id,stage,status,duration_seconds,version\n"
        "RUN-TEST,processing,pending,-10,Version 1\n",
        encoding="utf-8",
    )

    passed, message = validate_csv(invalid_file)

    assert passed is False
    assert "Negative duration" in message


def test_missing_input():
    """A nonexistent input file should be rejected."""
    passed, message = validate_csv("data/input/nonexistent.csv")

    assert passed is False
    assert "does not exist" in message


def test_invalid_duration_format(tmp_path):
    """A non-integer duration should be rejected."""
    invalid_file = tmp_path / "invalid-format.csv"
    invalid_file.write_text(
        "run_id,stage,status,duration_seconds,version\n"
        "RUN-TEST,processing,pending,abc,Version 1\n",
        encoding="utf-8",
    )

    passed, message = validate_csv(invalid_file)

    assert passed is False
    assert "Invalid integer duration" in message

"""Reusable helpers for Part 1: Python Foundations & Data Structures."""

def parse_int(value, field_name, failures):
    """Convert a CSV value to int; substitute 0 for blanks/bad values."""
    try:
        if value is None or str(value).strip() == "":
            raise ValueError("blank value")
        # CSV may encode likes/comments as strings such as '2189.0'.
        return int(float(value))
    except (TypeError, ValueError, OverflowError):
        failures[field_name] = failures.get(field_name, 0) + 1
        return 0


def parse_bool(value, field_name, failures):
    """Convert common CSV true/false representations to bool."""
    if isinstance(value, bool):
        return value
    normalized = str(value).strip().lower()
    if normalized in {"true", "1", "yes"}:
        return True
    if normalized in {"false", "0", "no"}:
        return False
    failures[field_name] = failures.get(field_name, 0) + 1
    return False

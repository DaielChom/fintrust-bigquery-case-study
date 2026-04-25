from validations import EXPECTED_RAW_ROW_COUNTS, all_ok, compare_expected_counts


def test_compare_expected_counts_succeeds_when_exact() -> None:
    actual = dict(EXPECTED_RAW_ROW_COUNTS)
    findings = compare_expected_counts(actual)
    assert all_ok(findings)


def test_compare_expected_counts_fails_on_mismatch() -> None:
    actual = dict(EXPECTED_RAW_ROW_COUNTS)
    actual["raw_fintrust.customers"] = 0
    findings = compare_expected_counts(actual)
    assert not all_ok(findings)
    assert any(f.code == "COUNT_raw_fintrust_customers" and not f.ok for f in findings)

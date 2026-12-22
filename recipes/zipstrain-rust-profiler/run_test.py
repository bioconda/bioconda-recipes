"""Run strict upstream parity in Conda's fixture-aware test environment."""

import hashlib
import importlib.metadata
import json
import platform
import shutil
from pathlib import Path

import pyarrow.parquet as pq
import pytest


DATA = Path("tests/data")
EXPECTED_HASHES = {
    "small.bam": "f2133bcedf5c4bbcb72e9440e3b103b83c69ceacb4597dec33e2bf11f6bc8f1c",
    "small.bam.bai": "6a3d9967fc3f738a1e8569ba7361aaa6be07b529115a11e0c536a6f2d8cf25a0",
    "small.bed": "b7020a1509bb8286ecf13670c59df9913bc4ee98172a2b6932d4fb0f9839d223",
    "small.stb": "8daf7802e0f6bd8c8ded6cd45945d15dddf822b61361d4de82c3298da1b2fa17",
    "genes.tsv": "9391bd35b13760ef8869ad7a813b0db97a4f635d8bbb3750b541c6de36ce56ee",
    "null_model.parquet": "992b57b9892a9955c1004a506ea502dec102236eb9fd4b7d9e719fe11e9cd0ae",
    "expected/small_profile.parquet": "3c1c617c1b91b2f3e672017195953706784e583f771ce6d56a0c49680b055d9b",
    "expected/small_gene_stats.parquet": "0e3c8d816beadd9b95a0b7073dfb90d38056b5fb126fa61f40cba55b8baa5b28",
    "expected/small_genome_stats.parquet": "009375813bf01ba4404e728fc763c159dbf01b2f9f580d8f83fb7e22298930f8",
}


def emit(label, value):
    print(f"PARITY {label} {json.dumps(value, default=str, sort_keys=True)}", flush=True)


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


class ParityResults:
    def __init__(self):
        self.passed = 0
        self.skipped = []

    def pytest_runtest_logreport(self, report):
        if report.when == "call" and report.passed:
            self.passed += 1
        if report.skipped:
            self.skipped.append(report.nodeid)


def main():
    emit("environment", {"platform": platform.platform(), **{
        name: importlib.metadata.version(name)
        for name in ("zipstrain", "zipstrain-rust-profiler", "duckdb", "polars", "pyarrow")
    }})
    for filename, expected_hash in EXPECTED_HASHES.items():
        actual_hash = sha256(DATA / filename)
        emit("input", {"file": filename, "sha256": actual_hash, "expected": expected_hash})
        assert actual_hash == expected_hash, f"Unexpected fixture bytes: {filename}"

    null_rows = pq.read_table(DATA / "null_model.parquet").to_pylist()
    emit("null-model", {
        "rows": len(null_rows),
        "coverage_min": min(row["cov"] for row in null_rows),
        "coverage_max": max(row["cov"] for row in null_rows),
        "max_error_counts": sorted({row["max_error_count"] for row in null_rows}),
    })

    assert importlib.metadata.version("zipstrain").split(".")[0] == "2"
    assert shutil.which("zipstrain-rust-profiler"), "Native profiler executable is missing"
    assert shutil.which("samtools"), "samtools is required for the upstream BAM parity tests"
    assert importlib.metadata.entry_points(group="zipstrain.profile_backends", name="rust_profiler")

    results = ParityResults()
    exit_code = pytest.main(
        ["-q", "-ra", "-s", "-p", "no:cacheprovider", "tests/test_profile_parity.py"],
        plugins=[results],
    )
    assert exit_code == pytest.ExitCode.OK, "Upstream native profiler parity tests failed"
    assert not results.skipped, f"Parity tests must not be skipped: {results.skipped}"
    assert results.passed >= 7, f"Expected the complete upstream suite, got {results.passed} tests"
    emit("result", {"passed": results.passed, "skipped": results.skipped})


if __name__ == "__main__":
    main()

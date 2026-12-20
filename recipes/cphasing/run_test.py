"""Verify native Hi-C and Pore-C output from the installed package."""
import json
import os
import random
import shutil
import subprocess
import sys
import tempfile
from importlib.resources import files
from pathlib import Path

from pyarrow.parquet import ParquetFile

from cphasing.pqs_validation import validate_pqs


pipeline = files("cphasing.pipeline")
for resource in ("Snakefile", "config.yaml", "cluster.yaml", "rules/mapping.smk"):
    assert pipeline.joinpath(resource).is_file(), resource

prefix = Path(sys.prefix)
private_chromap = prefix / "libexec/cphasing/_chromap"
assert private_chromap.is_file() and os.access(private_chromap, os.X_OK), private_chromap
assert not os.path.lexists(prefix / "bin/_chromap")
private_lib = private_chromap.parent / "lib/libpqsio.so"
assert private_lib.is_file()
assert not (prefix / "lib/libpqsio.so").exists()
assert not (prefix / "bin/pqsio").exists()
linkage = subprocess.check_output(["ldd", private_chromap], text=True)
library = next(line.split()[2] for line in linkage.splitlines() if "libpqsio.so =>" in line)
assert Path(library).resolve() == private_lib.resolve(), linkage
env = os.environ.copy()
env["PATH"] = os.pathsep.join(p for p in os.get_exec_path() if p and not shutil.which("_chromap", path=p))
assert shutil.which("_chromap", path=env["PATH"]) is None

with tempfile.TemporaryDirectory(dir=Path.cwd()) as directory:
    work = Path(directory)
    rng = random.Random(42)
    left, right = ("".join(rng.choices("ACGT", k=3000)) for _ in range(2))
    (work / "reference.fa").write_text(f">left\n{left}\n>right\n{right}\n")
    reverse = right[900:1050].translate(str.maketrans("ACGT", "TGCA"))[::-1]
    for name, sequence in (("sample_R1.fq", left[300:450]), ("sample_R2.fq", reverse)):
        (work / name).write_text(f"@pair1\n{sequence}\n+\n{'I' * len(sequence)}\n")

    subprocess.run([prefix / "bin/cphasing", "hic", "mapper", "-r", "reference.fa",
                    "-1", "sample_R1.fq", "-2", "sample_R2.fq", "-t", "1"],
                   cwd=work, env=env, check=True)
    config = json.loads((work / "sample.pairs.mapping.json").read_text())["config"]
    assert config["index_config"]["backend"]["path"] == str(private_chromap.resolve()), config
    assert config["native_pqs"] is True, config

    (work / "molecule.fa").write_text(f">molecule\n{left[200:1400]}{right[900:2200]}\n")
    subprocess.run([prefix / "bin/cphasing", "mapper", "reference.fa", "molecule.fa",
                    "-o", "molecule", "-t", "1"], cwd=work, env=env, check=True)

    for name, fmt, count in (("sample.pairs.pqs", "pairs", 1),
                             ("molecule.concat.pqs", "concat", 2),
                             ("molecule.pairs.pqs", "pairs", 1)):
        result = validate_pqs(work / name, expected_format=fmt)
        print(name, result)
        assert result.valid and result.q0_records == result.q1_records == count, result
        for partition in ("q0", "q1"):
            rows = [row for path in (work / name / partition).glob("*.parquet")
                    for row in ParquetFile(path).read().to_pylist()]
            assert len(rows) == count, rows
            if fmt == "pairs":
                assert {rows[0]["chrom1"], rows[0]["chrom2"]} == {"left", "right"}, rows

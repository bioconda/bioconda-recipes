"""Installed-package checks, copied into the Bioconda recipe by sync.py."""

import importlib
from importlib.metadata import distribution
from pathlib import Path
import shutil
import subprocess
import tempfile


entries = [e for e in distribution("jlsteenwyk-biokit").entry_points if e.group == "console_scripts"]
assert entries, "Missing console script metadata"
for entry in entries:
    executable = shutil.which(entry.name)
    assert executable, f"Missing executable: {entry.name}"
    assert callable(entry.load()), f"Invalid target: {entry.value}"
    result = subprocess.run(
        [executable, "--help"], capture_output=True, text=True, timeout=60,
    )
    assert result.returncode == 0, f"{entry.name}: {result.stdout}\n{result.stderr}"

for module in ("Bio", "matplotlib", "numpy"):
    importlib.import_module(module)


def run(*args):
    result = subprocess.run(args, capture_output=True, text=True, timeout=60)
    assert result.returncode == 0, result.stderr
    return result.stdout


with tempfile.TemporaryDirectory() as directory:
    directory = Path(directory)
    genome = directory / "genome.fa"
    genome.write_text(">a\nGGCCAT\n>b\nGCAT\n")
    assert float(run("bk_gc_content", str(genome)).strip()) == 0.6

    # Four-fold degenerate third positions A, T, G, C: both PR2 biases are 0.5.
    cds = directory / "cds.fa"
    cds.write_text(">g1\nGCAGCTGCGGCC\n")
    plot = directory / "pr2.png"
    output = run("bk_pr2", str(cds), "-p", "-o", str(plot))
    assert output.splitlines()[:2] == ["0.5\tmean_AT_bias", "0.5\tmean_GC_bias"], output
    assert plot.stat().st_size > 0

print(f"Verified {len(entries)} console scripts, runtime imports, GC content, and plotting")

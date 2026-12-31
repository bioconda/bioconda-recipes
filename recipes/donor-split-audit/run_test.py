"""Exercise the installed command with two synthetic study assignments."""

from importlib.metadata import version
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


cli = "donor-split-audit"
reported_version = subprocess.check_output([cli, "--version"], text=True, timeout=30).strip()
assert reported_version == f"{cli} {version(cli)}", reported_version

with TemporaryDirectory() as directory:
    root = Path(directory)
    assignments = root / "assignments.tsv"
    assignments.write_text(
        "fold\trole\tstudy\tdonor\tsample\tsection\tcell\tlabel\n"
        "example\ttrain\tstudy-a\talias-a\tsample-a\tsection-a\tcell-a\tclass-a\n"
        "example\ttest\tstudy-b\talias-b\tsample-b\tsection-b\tcell-b\tclass-b\n",
        encoding="utf-8",
    )
    unlinked = root / "unlinked.json"
    subprocess.run([cli, "audit", assignments, "--report", unlinked], check=True, timeout=30)
    assert json.loads(unlinked.read_text(encoding="utf-8"))["status"] == "eligible"

    crosswalk = root / "crosswalk.tsv"
    crosswalk.write_text(
        "study\tdonor\tcanonical_donor\n"
        "study-a\talias-a\tfictional-01\n"
        "study-b\talias-b\tfictional-01\n",
        encoding="utf-8",
    )
    linked = root / "linked.json"
    arguments = [assignments, "--donor-crosswalk", crosswalk, "--report", linked]
    audit = subprocess.run([cli, "audit", *arguments], capture_output=True, text=True, timeout=30)
    assert audit.returncode == 1, audit.stderr
    receipt = json.loads(linked.read_text(encoding="utf-8"))
    assert receipt["status"] == "blocked"
    assert receipt["folds"]["example"]["levels"]["linked_donor"]["crossing_keys"] == 1
    subprocess.run([cli, "verify", *arguments], check=True, timeout=30)

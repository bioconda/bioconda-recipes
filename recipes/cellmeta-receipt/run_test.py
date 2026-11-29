"""Exercise the installed command using one in-memory synthetic snapshot."""

import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


snapshot = {
    "schemaVersion": 1,
    "source": {"kind": "synthetic"},
    "columns": [{"name": "donor_code", "kind": "string"}],
    "observations": [{"id": "O-01", "values": ["001"]}],
}

with TemporaryDirectory() as directory:
    source = Path(directory) / "snapshot.json"
    source.write_text(json.dumps(snapshot), encoding="utf-8")
    output = subprocess.check_output(
        ["cellmeta-receipt", "check", str(source), str(source), "--counts-only"],
        timeout=30,
    )
    receipt = json.loads(output)
    assert receipt["compatible"] is True
    assert receipt["shape"]["before"]["observations"] == 1
    assert receipt["counts"]["unexpected"] == 0

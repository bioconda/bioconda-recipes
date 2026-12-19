"""Exercise installed fixtures in conda-build's test environment."""
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


request = Path(sys.prefix) / "share/variant-copilot/examples/workflow_request.json"
with TemporaryDirectory() as output:
    cli = ["variant-copilot", "--database", str(Path(output) / "trial.sqlite")]
    subprocess.run([*cli, "init"], check=True)
    workflow = json.loads(subprocess.check_output([
        *cli, "run-prepared", "--request", str(request),
    ]))
    assert workflow["counts"] == {"CLASSIFIED": 1, "REJECTED": 1, "REVIEW_REQUIRED": 2}
    replay = json.loads(subprocess.check_output([
        *cli, "replay", "--workflow-id", workflow["workflow_id"],
    ]))
    assert replay["status"] == "MATCH" and replay["differences"] == []

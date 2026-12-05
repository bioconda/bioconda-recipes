import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


with TemporaryDirectory() as output:
    cli = ["variant-copilot", "--database", str(Path(output) / "trial.sqlite")]
    subprocess.run([*cli, "init"], check=True)
    workflow = json.loads(subprocess.check_output([
        *cli, "run-prepared", "--request", "examples/workflow_request.json",
    ]))
    assert workflow["counts"] == {"CLASSIFIED": 1, "REJECTED": 1, "REVIEW_REQUIRED": 2}
    replay = json.loads(subprocess.check_output([
        *cli, "replay", "--workflow-id", workflow["workflow_id"],
    ]))
    assert replay["status"] == "MATCH" and replay["differences"] == []

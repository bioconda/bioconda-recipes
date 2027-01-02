"""Exercise the installed CLI on the upstream example without external tools."""

import csv
import subprocess
import tempfile
from pathlib import Path

import yaml

# Redirect results into a temporary directory while keeping the example's
# relative alignment and taxa paths resolved against its original config.
example = Path('examples/demo_project').resolve()
with tempfile.TemporaryDirectory(prefix='fair-phyloflow-package-test-') as temporary:
    root = Path(temporary)
    config = yaml.safe_load((example / 'project.yaml').read_text(encoding='utf-8'))
    config['project']['outdir'] = str(root / 'results')
    config['input']['alignments_dir'] = str(example / config['input']['alignments_dir'])
    config['input']['taxa_table'] = str(example / config['input']['taxa_table'])
    config_file = root / 'project.yaml'
    config_file.write_text(yaml.safe_dump(config), encoding='utf-8')
    subprocess.run(['fair-phyloflow', 'plan', str(config_file)], check=True)
    # A successful command must also produce a nonempty selection report.
    selected = root / 'results/03_loci/selected_loci.tsv'
    with selected.open(encoding='utf-8', newline='') as stream:
        assert list(csv.DictReader(stream, delimiter='\t')), 'Planning selected no loci'

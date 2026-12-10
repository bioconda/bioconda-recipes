import importlib.metadata
import os
from pathlib import Path
import subprocess
import tempfile

import MDAnalysis as mda
import numpy as np
import rmsx.core

assert importlib.metadata.version('rmsx') == os.environ['PKG_VERSION']
plot = Path(rmsx.core.__file__).parent / 'r_scripts/plot_rmsx.R'
assert plot.is_file()
assert 'install.packages(' not in plot.read_text()
with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    u = mda.Universe.empty(4, n_residues=4, atom_resindex=np.arange(4), trajectory=True)
    for name, value in [('names', ['CA'] * 4), ('resnames', ['ALA'] * 4),
                        ('resids', [1, 2, 3, 4]), ('segids', ['A']), ('chainIDs', ['A'] * 4)]:
        u.add_TopologyAttr(name, value)
    base = np.array([[0, 0, 0], [3, 0, 0], [0, 3, 0], [0, 0, 3]], dtype=float)
    u.atoms.positions = base
    pdb, xtc = root / 'input.pdb', root / 'input.xtc'
    u.atoms.write(str(pdb))
    with mda.Writer(str(xtc), n_atoms=4) as writer:
        for i in range(12):
            u.atoms.positions = base + np.array([[0, 0, 0], [i * .01, 0, 0], [0, i * .02, 0], [0, 0, i * .03]])
            u.trajectory.ts.time = i * 10
            writer.write(u.atoms)
    rmsx.core.run_rmsx(str(pdb), str(xtc), output_dir=str(root / 'result'), chain_sele='A',
                       num_slices=3, make_plot=True, verbose=False, overwrite=True)
    assert list((root / 'result').rglob('rmsd.csv'))
    assert list((root / 'result').rglob('rmsf.csv'))
    assert list((root / 'result').rglob('*.png'))
subprocess.run(['Rscript', '-e', 'stopifnot(all(vapply(c("ggplot2","viridis","dplyr","tidyr","stringr","readr","gridExtra","ggpattern"), requireNamespace, logical(1), quietly=TRUE)))'], check=True)

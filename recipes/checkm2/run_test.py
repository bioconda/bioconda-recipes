"""Gene calling and metadata under spawn: the two stages chklovski/CheckM2#97
broke, both of which run before DIAMOND opens the database."""
import multiprocessing as mp
import os
import sys
import tempfile

if __name__ == "__main__":
    mp.set_start_method("spawn")
    from checkm2.defaultValues import DefaultValues
    from checkm2.predictQuality import Predictor

    genomes = DefaultValues.TESTRUN_GENOMES
    stand_in = os.path.join(genomes, sorted(os.listdir(genomes))[0])  # existence is all it checks
    p = Predictor(genomes, tempfile.mkdtemp(), ".tst", 2, False, stand_in)
    p._Predictor__run_prodigal(None)
    faa = sorted(os.path.join(p.prodigal_folder, f) for f in os.listdir(p.prodigal_folder))
    meta = p._Predictor__calculate_metadata(faa)
    print(f"{len(faa)} protein files, metadata for {len(meta)}")
    sys.exit(0 if len(faa) == len(meta) == 3 else 1)

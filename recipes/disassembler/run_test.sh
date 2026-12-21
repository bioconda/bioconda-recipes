#!/bin/bash
# No pipefail: it would leak into the recipe's `test: commands:` and break them
set -ex

# merge: two shards of a walk cohort give the alignment one run over both wrote
disassembler merge --input tests/fixtures/merge/walk_shard_1.fasta tests/fixtures/merge/walk_shard_2.fasta \
    -o merged.fasta
cmp merged.fasta tests/fixtures/merge/walk_whole.fasta

# sieve
disassembler sieve --input tests/fixture_reconstructed.fasta -o sieved.fasta
test -s sieved.fasta

# stratify and tile on a small LexicMap table: a 12 nt CDS and four runs
printf '>test_cds\nATGGCTGAATAA\n' > ref.fasta
{
    printf 'query\tqlen\thits\tsgenome\tsseqid\tqcovGnm\tcls\thsp\tqcovHSP\talenHSP\tpident\tgaps\tqstart\tqend\tsstart\tsend\tqseq\tsseq\n'
    printf 'test_cds\t12\t2\tSRR001\tu1\t100.0\t1\t1\t50.0\t6\t100.0\t0\t1\t6\t1\t6\tATGGCT\tATGGCT\n'
    printf 'test_cds\t12\t2\tSRR001\tu2\t100.0\t1\t2\t50.0\t6\t100.0\t0\t7\t12\t1\t6\tGAATAA\tGAATAA\n'
    printf 'test_cds\t12\t1\tSRR002\tu3\t100.0\t1\t1\t100.0\t12\t91.7\t0\t1\t12\t1\t12\tATGGCTGAATAA\tATGGTTGAATAA\n'
    printf 'test_cds\t12\t1\tSRR003\tu4\t100.0\t1\t1\t100.0\t12\t91.7\t0\t1\t12\t1\t12\tATGGCTGAATAA\tATGTAGGAATAA\n'
    printf 'test_cds\t12\t1\tSRR004\tu5\t50.0\t1\t1\t50.0\t6\t100.0\t0\t1\t6\t1\t6\tATGGCT\tATGGCT\n'
} > hits.tsv
disassembler stratify --input hits.tsv -o cohort.txt
test -s cohort.txt
disassembler tile --ref ref.fasta --input hits.tsv -o tiled.fasta
grep -q '^>haplotype_00001 ' tiled.fasta

# tile in pieces, then merge: the same alignment
disassembler tile --ref ref.fasta --input hits.tsv -o parts/tiled.fasta --no-merge
disassembler merge --input parts/tiled.fasta -o remerged.fasta
cmp tiled.fasta remerged.fasta

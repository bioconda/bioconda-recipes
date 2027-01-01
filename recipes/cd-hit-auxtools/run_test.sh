#!/bin/bash
set -ex

cd-hit-lap 2>&1 | grep -qF 'Options'
read-linker 2>&1 | grep -qF 'Options'

# Paired-end deduplication: pairs r1 and r2 are exact duplicates, r3 is distinct.
A=ACGTACGTTAGCCGATTACGGATCCAGTTGACCATGGTACCAGT
B=TTGCAACGGTCAGTCCATGACTGATCGGATACGTAGCTAGCATG
C=GGCCTTAAGGCCTTAAGCGCGCATATATCGCGAATTCCGGAACC
D=CATGCATGGTACCTGAACTTGGCAAGTCGATGCTAGTCAGTACG
Q=$(printf 'I%.0s' $(seq 1 ${#A}))
printf '@r1/1\n%s\n+\n%s\n@r2/1\n%s\n+\n%s\n@r3/1\n%s\n+\n%s\n' "$A" "$Q" "$A" "$Q" "$C" "$Q" > in.1.fq
printf '@r1/2\n%s\n+\n%s\n@r2/2\n%s\n+\n%s\n@r3/2\n%s\n+\n%s\n' "$B" "$Q" "$B" "$Q" "$D" "$Q" > in.2.fq
cd-hit-dup -i in.1.fq -o out.1.fq -e 4 -i2 in.2.fq -o2 out.2.fq
test "$(grep -c '^@r' out.1.fq)" -eq 2
test "$(grep -c '^@r' out.2.fq)" -eq 2

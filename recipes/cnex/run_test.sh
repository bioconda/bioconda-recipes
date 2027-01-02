#!/bin/bash
set -euo pipefail

echo "== entry points =="
cnex --version
cnex --help > /dev/null
cnex setup

for tool in mertable validate assemble; do
    rc=0
    "$tool" --help > "$tool.help" 2>&1 || rc=$?
    test "$rc" -eq 1
    grep -q "Usage:" "$tool.help"
done

echo "== shared library resolution =="
ldd "$(command -v validate)" | grep -q "libparasail.so"
ldd "$(command -v assemble)" | grep -q "libparasail.so"
if ldd "$(command -v validate)" | grep "libparasail.so" | grep -q "not found"; then
    echo "libparasail.so not resolved" >&2
    exit 1
fi

echo "== python driver / config =="
CNEX_BIN="$(command -v cnex)"
PREFIX_DIR="$(cd "$(dirname "$(readlink -f "$CNEX_BIN")")/.." && pwd)"
export CNEX_HOME="${CNEX_HOME:-$PREFIX_DIR/share/cnex}"

python - <<'PY'
import os
import sys

home = os.environ["CNEX_HOME"]
sys.path.insert(0, home)
import config  # noqa: E402

for name in ("VALIDATE", "ASSEMBLE", "MERTABLE"):
    path = getattr(config, name)
    if not os.path.exists(path):
        raise SystemExit(f"{name} missing: {path}")
print("CNEX_HOME =", home)
print("config OK")
PY

echo "== end-to-end smoke test (mertable -> validate -> assemble) =="
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

python - <<'PY'
import random

random.seed(1)


def seq(n):
    return "".join(random.choice("ACGT") for _ in range(n))


elements = [seq(160) for _ in range(2)]
with open("tiny_msa.fa", "w") as fh:
    for element in elements:
        fh.write("###\n")
        for i in range(1, 5):
            fh.write(f">sp{i}\n{element}\n")

with open("tiny_genome.fa", "w") as fh:
    fh.write(">chr1\n")
    fh.write(seq(100) + elements[0] + seq(100) + elements[1] + seq(100) + "\n")
PY

mertable tiny_msa.fa -k 13 -c 4 -o tiny_mers.tsv
test -s tiny_mers.tsv

mkdir -p valout
validate tiny_genome.fa --mers tiny_mers.tsv --type genome -t 1 --output_dir valout --pigz pigz
test -s valout/Assemble.0.reads

assemble valout --mers tiny_mers.tsv -o tiny_contigs.fa
test "$(grep -c '^>' tiny_contigs.fa)" -ge 1

echo "smoke test OK"

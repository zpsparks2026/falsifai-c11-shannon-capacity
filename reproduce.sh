#!/usr/bin/env bash
# Reproduce the exact S038 source-generation and kernel-build sequence.
# Requires Bash, Git, Python 3, GNU coreutils, Elan/Lean 4.36.0, network for pinned dependencies.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
echo "Reproduction directory: $WORK"
mkdir "$WORK/evidence"
git init "$WORK/c11-lean"
git -C "$WORK/c11-lean" remote add origin https://github.com/Hallllllll/c11-shannon-capacity-lean4.git
git -C "$WORK/c11-lean" fetch --depth=1 origin 3326aab9a574d33f59ddbee9aefc8f88f1f538ff
git -C "$WORK/c11-lean" checkout --detach FETCH_HEAD
cd "$WORK/c11-lean"
test "$(git rev-parse HEAD)" = "3326aab9a574d33f59ddbee9aefc8f88f1f538ff"
test "$(git hash-object lifting/emit_tables.py)" = 075e431f069c4d99dbbca940d817981121556146
test "$(git hash-object Data.lean)" = 3e55b416d19c17e525aea5fb8ee384a2bc3c76af
test "$(git hash-object Main.lean)" = 2715b87c71f163d0bc38fee2a3528bcaea1e0f89
test "$(git hash-object lake-manifest.json)" = 8bc06ca9796ac9bdb59c349415c46af1e7b46fb8
test "$(cat lean-toolchain)" = leanprover/lean4:v4.36.0
test "$(git hash-object "$ROOT/certificate.json")" = 05021dd972f7a6ca4a2f1a9db1c947a1cd3045ab
echo "fd5f79d1a7091ed75ffa046fbf13871e4f02d880528bc4ad7e0c2867490e1f05  $ROOT/certificate.json" | sha256sum -c -
echo "4c0dac8469c0fe1017b83011e07ac89ee2e85ca86d277e93787bd27163657ba6  $ROOT/lean/Main.lean" | sha256sum -c -
python3 -I -B "$ROOT/lean/prepare_tagged.py" "$ROOT/certificate.json" "$WORK/evidence" .
python3 -I -B lifting/emit_tables.py "$WORK/evidence/tagged.json" .
cp "$ROOT/lean/Main.lean" Main.lean
lean --version
lake exe cache get
test "$(git hash-object lake-manifest.json)" = 8bc06ca9796ac9bdb59c349415c46af1e7b46fb8
lake build Main 2>&1 | tee "$WORK/evidence/build.log"
lake env lean Main.lean 2>&1 | tee "$WORK/evidence/axioms.log"
python3 - "$WORK/evidence/axioms.log" <<'PY'
import pathlib,re,sys
s=pathlib.Path(sys.argv[1]).read_text()
for name in ("frozen_cardinality","strict_cardinality_gain","integer_comparison","integer_upper_enclosure","middle_comparison","exists_code","independence","root_bound","record_bound","strict_root_comparison","c11LowerBound"):
    m=re.search(r"'OddCycle\.Certificate\."+name+r"' depends on axioms:\s*\[([^\]]*)\]",s,re.S)
    if m is None and re.search(r"'OddCycle\.Certificate\."+name+r"' does not depend on any axioms",s): continue
    assert m is not None, "Missing axiom audit: "+name
    a={x.strip() for x in m[1].split(",") if x.strip()}
    assert a <= {"propext","Classical.choice","Quot.sound"}, (name,a)
    print(name,sorted(a))
assert not re.search(r"declaration uses 'sorry'|sorryAx|Lean\.ofReduceBool",s)
print("Only standard axioms in audited theorem dependencies.")
PY
echo "Evidence: $WORK/evidence"

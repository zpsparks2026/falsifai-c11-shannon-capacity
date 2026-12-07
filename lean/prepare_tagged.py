"""S038 exact context-tagging of the actual S037 native candidate.

A tag denotes one positive-weight (DAG node, label). Cross-context separation
is false; same-context separation is a sound all-pairs physical relation.
All nonzero words are retained in their original rows and child positions.
The upstream Hall/BPZ kernel checks the resulting certificate independently.
This model-authored transform is not a new native discovery or a proof by itself.
"""
import hashlib
import json
import sys
from math import prod
from pathlib import Path

source, evidence, dest = map(Path, sys.argv[1:])
raw = source.read_bytes()
assert hashlib.sha256(raw).hexdigest() == "fd5f79d1a7091ed75ffa046fbf13871e4f02d880528bc4ad7e0c2867490e1f05"
c = json.loads(raw)
assert c["n"] == 11 and c["dimension"] == 213 and c["base_dimension"] == 3 and c["root"] == "n31"
A = 58
assert len(c["bases"]["v"]) == A
M = int(c["M"])
assert M == 15609924703245339893984806083857259279882332157558635066777799255021926625201087021646621462775492801573546067359710286093618411557986458485991942940970339
prior = 15609441930192303078363505027526726596098546226665470139139254133641276387360497827971467647831998603482948067017717421659860346285295480547573495415910142
num = 5295569593663310722616297328200
den = 10**30
assert prior*den**213 < num**213 < M*den**213 < (num+1)**213
assert (num*10+1)**213 < M*(den*10)**213

def far(x, y):
    return any(2 <= ((x//11**j)%11-(y//11**j)%11)%11 <= 9 for j in range(3))

def matrix():
    return [[False]*A for _ in range(A)]

tags, reverse, weights, dims, rel, positive = {}, [], {}, {}, {}, {}
def allocate(name, mass):
    tags[name] = {}
    for i, w in enumerate(mass):
        if w:
            tags[name][i] = len(reverse)
            reverse.append([name,i])

base = c["bases"]["v"]
weights["v"] = [len(row) for row in base]
dims["v"] = 3
allocate("v", weights["v"])
assert len(reverse) == 12
rel["v"] = matrix()
inside_pairs, omitted, kept = 0, 0, 0
for i, row in enumerate(base):
    assert len(set(row)) == len(row)
    assert all(type(x) is int and 0 <= x < 1331 for x in row)
    for j, x in enumerate(row):
        for y in row[:j]:
            assert far(x,y)
            inside_pairs += 1
    for j in range(i):
        if row and base[j]:
            rel["v"][i][j] = rel["v"][j][i] = all(far(x,y) for x in row for y in base[j])

stats = {}
for node in c["nodes"]:
    name, kids = node["name"], node["children"]
    rows = c["tables"][node["table"]]
    assert len(rows) == (1 if name == c["root"] else A)
    assert name not in weights and all(k in weights for k in kids)
    live = []
    for row in rows:
        assert len({tuple(w) for w in row}) == len(row)
        filtered = []
        for w in row:
            assert len(w) == len(kids) and all(type(a) is int and 0 <= a < A for a in w)
            if all(weights[k][a] > 0 for k,a in zip(kids,w)):
                filtered.append(w)
            else:
                omitted += 1
        kept += len(filtered)
        live.append(filtered)
    def apart(u,v):
        return any(rel[k][a][b] for k,a,b in zip(kids,u,v))
    rr = matrix()
    mass = []
    for i,row in enumerate(live):
        for j,u in enumerate(row):
            for v in row[:j]:
                assert apart(u,v), ("inside",name,i,u,v)
                inside_pairs += 1
        mass.append(sum(prod(weights[k][a] for k,a in zip(kids,w)) for w in row))
        for j in range(i):
            if row and live[j]:
                rr[i][j] = rr[j][i] = all(apart(u,v) for u in row for v in live[j])
    weights[name], dims[name], rel[name], positive[name] = mass, sum(dims[k] for k in kids), rr, live
    if name != c["root"]:
        allocate(name,mass)
    stats[name] = {"dimension":dims[name],"positive_rows":sum(x>0 for x in mass),"words":sum(map(len,live)),"separated_pairs":sum(map(sum,rr))//2}
assert weights[c["root"]] == [M] and dims[c["root"]] == 213
K = len(reverse)
assert (K,omitted,kept,inside_pairs) == (335,138,8385,284950)
global_sep = [[False]*K for _ in range(K)]
for name, mapping in tags.items():
    for i, ti in mapping.items():
        for j, tj in mapping.items():
            global_sep[ti][tj] = rel[name][i][j]
assert all(not global_sep[i][i] and all(global_sep[i][j] == global_sep[j][i] for j in range(K)) for i in range(K))
tagged_base = [[] for _ in range(K)]
for i,t in tags["v"].items():
    tagged_base[t] = base[i]
tables = {}
for node in c["nodes"]:
    name,kids = node["name"],node["children"]
    root = name == c["root"]
    rows = [[] for _ in range(1 if root else K)]
    for i,row in enumerate(positive[name]):
        if not row:
            continue
        t = 0 if root else tags[name][i]
        rows[t] = [[tags[k][a] for k,a in zip(kids,w)] for w in row]
        # Inverse map checks the exact original child context AND symbol.
        assert [[reverse[a] for a in w] for w in rows[t]] == [[[k,a] for k,a in zip(kids,w)] for w in row]
    tables[node["table"]] = rows
tagged = dict(c, bases={"v":tagged_base},sep=global_sep,tables=tables)
out = evidence/"tagged.json"
out.write_text(json.dumps(tagged,separators=(",",":"))+"\n",encoding="utf-8")
manifest = {"schema":"s038-context-tagging.v1","input_sha256":hashlib.sha256(raw).hexdigest(),"tagged_sha256":hashlib.sha256(out.read_bytes()).hexdigest(),"tag_reverse_map":reverse,"tag_count":K,"zero_mass_words_removed":omitted,"positive_words_retained":kept,"inside_pair_checks":inside_pairs,"node_stats":stats,"exact_mass":str(M),"dimension":213,"strict_endpoint":"5.295569593663310722616297328200","prior_mass":str(prior),"scope":"lossless physical positive-word encoding; kernel proof pending"}
(evidence/"tag-map.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")

# Existing CheckedBase.realise and Hall's unchanged emitter use the global
# relation. The base family is supported only on the first twelve tags. Restrict
# the computational base obligations to Fin 12; empty rows prove the rest.
def lean_list(xs):
    return "["+", ".join(map(str,xs))+"]"
masks = [sum(1<<j for j,b in enumerate(row) if b) for row in global_sep]
data = r"""import CheckedBase

namespace OddCycle.Certificate
open OddCycle.CheckedBase
abbrev A := Fin 335

private def sepMasks : Array Nat := #[MASKS]
def sep (i j : A) : Bool :=
  (sepMasks[i.val]?.getD 0).testBit j.val

private def rowData : Array (List Nat) := #[ROWS]
def rows (i : A) : List Nat :=
  if i.val < 12 then rowData[i.val]?.getD [] else []

private def embedBase (i : Fin 12) : A := ⟨i.val, by omega⟩

set_option maxRecDepth 1000000
set_option maxHeartbeats 0

private theorem smallHi : ∀ i : Fin 12, inside (rows (embedBase i)) = true := by decide

private theorem smallHc : ∀ i j : Fin 12,
    sep (embedBase i) (embedBase j) = true →
    between (rows (embedBase i)) (rows (embedBase j)) = true := by decide

theorem hi (i : A) : inside (rows i) = true := by
  by_cases h : i.val < 12
  · have he : embedBase ⟨i.val,h⟩ = i := Fin.ext rfl
    simpa only [he] using smallHi ⟨i.val,h⟩
  · simp [rows,h,inside]

theorem hc (i j : A) (hab : sep i j = true) : between (rows i) (rows j) = true := by
  by_cases h : i.val < 12
  · by_cases k : j.val < 12
    · have he : embedBase ⟨i.val,h⟩ = i := Fin.ext rfl
      have hf : embedBase ⟨j.val,k⟩ = j := Fin.ext rfl
      have hh := smallHc ⟨i.val,h⟩ ⟨j.val,k⟩
      rw [he,hf] at hh
      exact hh hab
    · simp [rows,k,between,List.all_eq_true]
  · simp [rows,h,between]

def base := realise sep rows hi hc
def weights (i : A) : Nat := (rows i).length

theorem base_weights (i : A) : base.w i = weights i := by
  rw [base, realise_w]
  rfl

end OddCycle.Certificate
"""
data = data.replace("MASKS",", ".join(map(str,masks))).replace("ROWS",",\n  ".join(lean_list(r) for r in tagged_base[:12]))
(dest/"Data.lean").write_text(data,encoding="utf-8")
print("S038 exact context tags",K,"positive entries",kept,"zero-mass omitted",omitted,"inside pairs",inside_pairs,"mass",M,flush=True)

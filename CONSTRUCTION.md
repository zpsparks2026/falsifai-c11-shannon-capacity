# Mathematical construction

Let C11 have vertex set Z/11Z with adjacent vertices differing by ±1. Distinct words in its strong power are nonadjacent when at least one coordinate differs by a residue in {2,3,4,5,6,7,8,9}. The 213-dimensional certificate uses a finite directed acyclic graph of substitutions rooted at n31, with a three-coordinate base.

Each nonempty base row is checked for pairwise separation. For each substitution, child rows form product rectangles; two positive rectangles are separated when some corresponding child-row pair is separated. Pairwise disjointness and independence permit exact summation of product cardinalities. Positive-weight rows are assigned distinct context tags, with separation between different contexts conservatively set to false. Zero-mass words are omitted without altering the cardinality. The exact S038 transform retains 8,385 positive entries, omits 138 zero-mass entries and constructs 335 context tags. Its independent geometry audit reports 45,451 base-pair and 1,609,453 table-pair checks; the tagging transform checks 284,950 within-row pair obligations including the base. The pinned Hall/Buys–Polak–Zuiddam Lean infrastructure checks the base, all substitutions, and the final independence assertion.

The exact cardinality is

```
15609924703245339893984806083857259279882332157558635066777799255021926625201087021646621462775492801573546067359710286093618411557986458485991942940970339
```

Write p = 5295569593663310722616297328200, q = 10^30. Exact natural-number arithmetic verifies

p^213 < M q^213 < (p+1)^213.

The Lean source additionally proves an intermediate strict rational comparison and the unconditional theorem p/q < ShannonBounds.shannonCapacity (SimpleGraph.cycleGraph 11). Consequently the displayed lower bound is strict. No assertion is made about a matching upper bound.

The computational improvement is a context-local optimization of a prior recursive 213-coordinate construction, not the original discovery of the underlying substitution method. See ATTRIBUTION.md.

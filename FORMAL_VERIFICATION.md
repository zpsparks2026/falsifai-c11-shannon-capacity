# Formal verification

Final witness: S037, exact Git blob `05021dd972f7a6ca4a2f1a9db1c947a1cd3045ab`, SHA-256 `fd5f79d1a7091ed75ffa046fbf13871e4f02d880528bc4ad7e0c2867490e1f05` (107,838 bytes).

S038 kernel run 47913764817, job 146957938251, source commit `d8e47a3a48dfce3deaef59d111bb71c3870be536`. Actual successful compiler output records 4,244 jobs. Lean 4.36.0. The theorem is `OddCycle.Certificate.c11LowerBound` in [lean/Main.lean](lean/Main.lean), and its target is the actual eleven-cycle `SimpleGraph.cycleGraph 11`, not an abstract surrogate.

```text
'OddCycle.Certificate.c11LowerBound' depends on axioms: [propext, Classical.choice, Quot.sound]
Build completed successfully (4244 jobs).
```

The exact Main.lean SHA-256 is `4c0dac8469c0fe1017b83011e07ac89ee2e85ca86d277e93787bd27163657ba6`. The original proof artifact (ID 16103480163, 133,386 bytes, SHA-256 `4e855b6c03bae8ef0be8ea01224837fdac92ac9c9262ea82436a5d26368f2b95`) was independently downloaded and audited before publication; it remains in the private Actions archive, with permanent original ZIP transfer outstanding at initial release. The public source, pinned dependencies and selected raw compiler lines are retained here. The original private native archive was permanently preserved separately. No private runtime or internal logs are published.

The proof workflow used the upstream revision `3326aab9a574d33f59ddbee9aefc8f88f1f538ff`, exact pinned emitter and mathlib manifest. The archive audit confirmed that the formal input certificate is byte-identical to the native witness. [Compiler excerpt](verification/compiler-excerpt.log) and [reproduction script](reproduce.sh).

This is machine verification, not independent human certification. The public reproduction wrapper has now passed a fresh-checkout CI run; see below.


## Public clean-checkout replay — December 7, 2026

The [public GitHub Actions replay](https://github.com/zpsparks2026/falsifai-c11-shannon-capacity/actions/runs/47938510602), job 147045477370, completed successfully from the published repository, with 4,244 build jobs and exactly the three standard axioms for `OddCycle.Certificate.c11LowerBound`. [Actual compiler excerpt](verification/public-replay.log). This is a separate public build, not independent human or registry certification.

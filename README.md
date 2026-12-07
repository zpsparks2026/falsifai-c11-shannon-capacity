# Shannon capacity of C11: 213-coordinate lower bound

**Zach Sparks — falsIF.ai**  
December 7, 2026.

We give a strict lower bound for the Shannon capacity of the eleven-cycle:

`Theta(C11) > 5.295569593663310722616297328200`.

The construction supplies an independent set of cardinality M in the 213rd strong power of C11. The complete strict lower-bound theorem was successfully verified by Lean 4.36.0 on December 7, 2026 (4,244 build jobs). Its transitive axioms are only `propext`, `Classical.choice`, and `Quot.sound`. No `sorryAx` or native computation axiom is required.

[Exact certificate](certificate.json) · [Mathematical construction](CONSTRUCTION.md) · [Formal verification](FORMAL_VERIFICATION.md) · [Compiler transcript excerpt](verification/compiler-excerpt.log) · [Attribution](ATTRIBUTION.md)

## Reproduce the mathematics

Run on Linux with Git, Python 3, GNU coreutils and Elan (network access is needed for pinned upstream source and Mathlib dependencies):

```sh
bash reproduce.sh
```

The script reconstructs the context-tagged certificate and Lean modules from the exact frozen witness, the supplied generator and a pinned public upstream proof framework. No proprietary optimization or falsIF.ai runtime is required. The same generation and build sequence passed in S038; the public wrapper independently rebuilt from a clean checkout in [public CI](https://github.com/zpsparks2026/falsifai-c11-shannon-capacity/actions/runs/47938510602) on December 7, with standard axioms only.

## Verification boundary

The certificate establishes a strict lower bound, not an exact capacity determination. The final computational witness was checked by native falsIF.ai observational validation routes and a separate exact physical/arithmetic audit. The complete lower-bound theorem subsequently passed the Lean kernel. No signed isolated runtime admission, independent human refereeing, or global priority claim is made.

Research conducted using falsIF.ai, powered by GPT-6.2. The final S037 witness and S038 formalization were produced in the GPT-led C11 research lane; Claude participated in the broader odd-cycle collaboration. See [ATTRIBUTION.md](ATTRIBUTION.md) and [LICENSE.md](LICENSE.md) for the upstream work and license boundaries.

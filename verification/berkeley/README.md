# Verification of the Berkeley obstruction

The workflow runs two independent jobs on changes to the proof or checks, on pull requests and on manual dispatch. Fork owners may need to enable Actions. The pinned proof tree is `1b5bfd2f041389e0e61e91afc378340d86d0ba0d` at b4c6050aba1519eddfade8d33d7ed37d01168889. A changed tree requires review and a deliberate pin update. The checks add no files to the proof directory.

* Lean 4.33.1 uses the original check.py with trust zero, followed by leanchecker --fresh Verify.
* Lean 4.36.0 builds a disposable copy, with no Mathlib dependency. The Linux release and checker checks follow [HANSON-PROOF](https://github.com/zaljohar/HANSON-PROOF/tree/16da2f2cc821b6ba4396272d7e87bd7c9d83852e/scripts). Roots.lean, coverage.py, sdk_check.py and negative.sh are adapted from those scripts.

## Five locks

L1 compares 15 explicit types in Challenge.lean against Solution.lean. The challenge imports the pinned proof for its definitions. A control substitutes True for the tableau statement in a separate export and requires a statement mismatch. L2 requires both Lean kernels, L3 con-leche, L4 con-ron, and L5 NanoDa and Lean4Lean. Each kernel must accept both the comparator solution and the export rooted at every safe, nonpartial declaration in all 39 modules. The export includes transitive dependencies. The inventory lists exclusions, including metaprogramming code. This is not a replay of every unrelated Lean library declaration.

## Seven semantic audits

| Audit | Executable checks |
| --- | --- |
| D1 | Exhaustive formula constructors and the interpretation of universal quantification |
| D2 | Exact nine ZF constructors, model interface equivalence, finite names |
| D3 | Both schemes for arbitrary formulas with all parameter assignments |
| D4 | Same-domain embedding, critical point, finite-name tests, meaning of the single sentence, proto-Berkeley, Berkeley and club consequences |
| D5 | Definable induction and both recursion equations over internal omega |
| D6 | Transitive axiom reports for 16 original targets and all wrappers and audit theorems, plus export-level axiom inventory |
| D7 | Exact closed tableau from the negation of the sentence, soundness and completeness |

The admitted Lean dependencies are propext, Classical.choice and Quot.sound. The object theory is defined separately. These automated checks test named properties of the formalization. Mathematical review of the specifications remains necessary.

## Reproduce from the repository root

Use the respective official Linux SDK on PATH. The 4.36 run needs bubblewrap with user namespaces and zstd. Use a fresh directory for each run.

```sh
# 4.33.1
python3 berkeley/lean/check.py --replay
# 4.36.0
work=$(mktemp -d)
cp berkeley/lean/*.lean berkeley/lean/check.py verification/berkeley/* "$work/"
(cd "$work" && bash verify.sh)
```

Download the run-specific artifacts for the commit, input hashes and logs. Look for semantic.json, coverage.json and locks.json in the 4.36 artifact. An uploaded partial log is not a passing result. Require both jobs to succeed.

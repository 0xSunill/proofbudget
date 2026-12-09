# Verification scope

## The completed theorem

`ProofBudget.Budget` records `total`, `available`, `reserved`, and `spent` as `Nat`. All four quantities must count the same indivisible unit. The record constructor accepts any four natural numbers. `Budget.Conserved` is a separate predicate on that record. [Model source](../lean/ProofBudget/Budget.lean)

Inside the `ProofBudget` namespace the theorem has this signature.

```lean
theorem Budget.reserved_add_spent_le_total (b : Budget) (h : b.Conserved) :
    b.reserved + b.spent ≤ b.total
```

The premise `h` states `b.available + b.reserved + b.spent = b.total`. Adding a natural number to `reserved + spent` can only increase it or leave it equal. Regrouping the sum then lets the proof substitute `b.total` using `h`. The bound applies to every snapshot satisfying that premise, including zero balances.

For example, 40 available, 50 reserved, and 10 spent account for a total of 100. The theorem bounds the 60 promised or spent units by 100. A record with 0 available, 110 reserved, and 10 spent also type-checks with total 100, but fails the premise. `Nat` provides non-negativity by construction. Conservation and bounds on particular debits require separate evidence. In particular, `Nat` subtraction truncates at zero, so a transition must establish sufficient funds before subtracting.

## Specifications for future operations

The following are obligations for the planned accounting core. Only the snapshot representation, conservation predicate, and conditional bound above exist today.

| Scope | Property | Required behavior |
| --- | --- | --- |
| Snapshot | Resource conservation | `available + reserved + spent = total`. Initialization must establish the equation and every accepted operation must preserve it. |
| Snapshot with reservation records | Aggregate consistency | `reserved` equals the sum of the outstanding amounts of all active reservations. A closed reservation contributes zero. |
| Transition | Fixed allocation | For every ordinary accounting step, `total_before = total_after`. For example, increasing both `available` and `total` by 1 would conserve units within each snapshot while creating an extra unit. |
| Transition | Bounded reservation | Accept a hold of `q` only when `q ≤ available_before`. Move exactly `q` from available to reserved. |
| Transition | Bounded settlement | Charge `used` only against an active hold with `used ≤ held`. Close that hold and add exactly `used` to spent. |
| Transition | Bounded refund | On settlement, return exactly `held − used` to available. On cancellation, return the outstanding hold. The refund is bounded by this reservation's outstanding amount. |
| Transition | Rejection safety | Rejecting a request preserves the entire accounting state, including the reservation records. |
| Event sequence | Single settlement | Each reservation identity can be settled successfully at most once over its lifetime. Settlement after cancellation and repeat settlement must be rejected. |
| Event sequence | Preservation from creation | Every reachable state conserves resources and agrees with the initial allocation. Once holds exist, every reachable state must also satisfy aggregate consistency. |
| Event sequence | Deterministic replay | Replaying the same ordered events from the same initial state produces the same outcomes and final state. Any inputs affecting the result, including assigned reservation identities, must be reproducible. |

At creation, all units should be available. To establish the fixed budget, the starting balances must conserve units and the starting total must equal the requested allocation. An initializer that always returned four zeros would satisfy conservation even for a nonzero request.

To prove preservation over arbitrary finite histories, use initialization as the base case and the preservation proof for each operation as the induction step. Assuming conservation of the *output* in a transition theorem would leave that step open. Replay also requires defined event and rejection semantics.

## Reproducing the checks

From `lean/`, run the same library build and dependency audit used in CI.

```sh
lake build
lake lean Verify.lean
```

The package treats Lean warnings as errors, including the diagnostic for unfinished proofs. The audit checks that the library imports every module under `ProofBudget/`, then inspects declarations and their transitive axiom dependencies. It also checks the exact `#print axioms` result for the snapshot bound. To display that result directly, run this after building. [Local audit](../lean/Verify.lean) · [Lean proof validation](https://lean-lang.org/doc/reference/latest/ValidatingProofs/)

```sh
lake env lean --stdin <<'LEAN'
import ProofBudget
#print axioms ProofBudget.Budget.reserved_add_spent_le_total
LEAN
```

Lean 4.36.0 reports zero axioms for the bound. Across the library, the audit permits only Lean’s `propext` (propositional extensionality), used by the automatically generated `Budget.mk.injEq` lemma. A dependency on a custom axiom or on `sorryAx` fails the audit, including through a helper declaration. The theorem’s parameter `h` is an explicit premise at every use.

GitHub Actions runs both checks on pushes and pull requests. The Lean action runs in `lean/`, where Elan reads `lean-toolchain`, and builds without restoring a prior Lake build. [Workflow](../.github/workflows/verify.yml) · [Lean action configuration](https://github.com/leanprover/lean-action/blob/v1.7.1/README.md)

## Trust and integration boundaries

Proof checking trusts the Lean kernel, its imported environment, and the integrity of the pinned toolchain and the machine running it. Tactics construct terms that the kernel checks. Reviewers must still check that the definitions and theorem statement express the intended accounting rule. Executing compiled Lean code additionally trusts the compiler and runtime.

The current theorem concerns a single value in memory. Even a balanced snapshot can omit a promise made by a second worker. A runtime sharing a budget must make each accepted reservation atomic and account for each outstanding promise. The external system still controls what it consumes. Storage, recovery, external charges, and concurrency each need their own correctness argument.

After the accounting core matures, evaluate two Rust integration paths. Calling the verified operations directly leaves the interface responsible for units, integer conversions, ownership, and synchronization. For an independent implementation, define a correspondence between Rust and Lean states and prove that each Rust operation, including its error paths, matches the modeled operation. Tests can exercise that correspondence. Evaluate tool support on the actual Rust features used before choosing a translation or proof strategy. [Aeneas](https://github.com/AeneasVerif/aeneas) · [Google Anneal](https://github.com/google/anneal)

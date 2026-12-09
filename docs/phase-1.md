# Phase 1 · Reading a budget proof

Two workers each read an available balance of 100. Each gets permission to use 60. If both write back 40 available and 60 reserved, the final snapshot still sums to 100 even though two callers hold promises totaling 120. A reservation needs to check availability and record the promise in one atomic operation. A service charging for actual work also needs to enforce the limit it accepted.

Before designing that operation, we can answer a smaller question. Suppose a snapshot accounts for every unit. How much can already be promised or spent?

## Open the Lean project on Ubuntu

Elan plays the role of `rustup`. It reads `lean/lean-toolchain` to select Lean 4.36.0. The toolchain includes Lake, the package and build tool. For a fresh Ubuntu account, run the following once. [Official Ubuntu installation guide](https://lean-lang.org/install/manual/) · [Lean 4.36.0 release](https://github.com/leanprover/lean4/releases/tag/v4.36.0)

```bash
sudo apt install git curl
curl -fsSL https://elan.lean-lang.org/elan-init.sh | sh
source "$HOME/.elan/env"
```

From the repository root, build the library. On first use Elan fetches the pinned toolchain.

```bash
cd lean
lean --version
lake build
```

`lakefile.toml` declares the library. Lake starts with `ProofBudget.lean`, follows its import to `ProofBudget/Budget.lean`, and checks both files. To see the goal at each line in VS Code, install the official Lean 4 extension (`leanprover.lean4`), open the `lean/` folder, and place the cursor inside the proof in `ProofBudget/Budget.lean`. [Lake reference](https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/) · [Editor setup](https://lean-lang.org/install/manual/)

## Read the model

`structure Budget where` introduces a record and its named fields, much like a Rust struct. Each field has type `Nat`, the natural numbers starting at zero, with no fixed upper bound. Pick one resource and unit for the whole snapshot, such as tokens. The model cannot tell tokens from cents. [Budget source](../lean/ProofBudget/Budget.lean) · [Lean natural numbers](https://lean-lang.org/doc/reference/latest/Basic-Types/Natural-Numbers/)

`def Budget.Conserved (b : Budget) : Prop := …` defines a function. Its input is a budget named `b`. Its result is a proposition, a statement for which Lean can ask for a proof. The expression after `:=` states that the three balances sum to the total recorded in this snapshot. Keeping `total` as a field gives us an independent quantity against which to check the sum.

| Total | Available | Reserved | Spent | What the snapshot says |
| ---: | ---: | ---: | ---: | --- |
| 100 | 40 | 50 | 10 | Accounts for all 100 units. Of those, 60 are promised or used. |
| 100 | 0 | 110 | 10 | Promises or uses 120 units. The conservation premise fails. |

Both rows are representable as a `Budget`. For a fixed allocation, each accepted operation will need to preserve both this equation and the original `total`. A buggy reservation could increase `reserved` and `total` by 10 and still balance the books.

## Follow the proof

```lean
theorem Budget.reserved_add_spent_le_total (b : Budget) (h : b.Conserved) :
    b.reserved + b.spent ≤ b.total := by
  calc
    b.reserved + b.spent ≤ b.available + (b.reserved + b.spent) :=
      Nat.le_add_left (b.reserved + b.spent) b.available
    _ = b.total := by
      rw [← Nat.add_assoc]
      exact h
```

Read the signature aloud as “give me any budget `b` and a proof `h` that it conserves units, and I will give you a proof that reserved plus spent fits within its total.” The colon after the arguments introduces the conclusion. `namespace ProofBudget` and its matching `end` in the source group the declarations under the project name.

1. `theorem` names a statement and its proof. `by` opens a tactic block where each instruction helps construct that proof. `calc` lets us chain comparisons, and `_` at the start of the next line repeats the preceding right-hand expression.
2. `Nat.le_add_left n m` proves `n ≤ m + n`. Here `n` is everything promised or used, and `m` is the available balance. Adding available units cannot make the sum smaller. Spaces apply a function or theorem to its arguments.
3. The remaining goal is `available + (reserved + spent) = total`. The tactic `rw [← Nat.add_assoc]` uses associativity backwards to regroup the left side as `(available + reserved) + spent`.
4. `exact h` supplies a proof of precisely that equality. Lean can unfold `Conserved` to see the match.

Lean translates those steps into a proof term. Its kernel type-checks the term against the theorem statement. This covers every natural-number snapshot satisfying the premise, including zero budgets. For execution, Lean also has a compiler. Running a calculation on one snapshot exercises that separate path. [Lean’s elaboration, kernel and compiler](https://lean-lang.org/doc/reference/latest/Elaboration-and-Compilation/)

From `lean/`, inspect the theorem's logical dependencies after building. The first line loads the project, and the second asks Lean to list any axioms used by this specific proof.

```bash
lake env lean --stdin <<'LEAN'
import ProofBudget
#print axioms ProofBudget.Budget.reserved_add_spent_le_total
LEAN
```

Lean 4.36.0 reports that the theorem uses no axioms. The parameter `h` is still essential. To use the result for a particular snapshot, you must supply a proof that the snapshot satisfies the conservation equation.

## Phase 1 development record

The model now includes the snapshot, the conservation predicate, and the conditional bound. For the two examples above, Lean evaluates `reserved + spent` to 60 and 120 respectively. The first record satisfies the predicate and the second violates it. You can reproduce the library's proof checks with `lake build` and `lake lean Verify.lean`. [Verification scope and assumptions](verification.md)

Creation is the next exercise for review. After that review, practice inductive types, pattern matching, and induction on budget examples before beginning the reservation phase.

## Your first change

Add `Budget.create (total : Nat) : Budget` using `def` inside the existing namespace in `Budget.lean`. Put all units in `available`, with zero reserved and zero spent. Lean record literals have the form `{ field := value, … }`.

Then prove the following statement for any starting allocation.

```lean
theorem Budget.create_conserves (total : Nat) : (Budget.create total).Conserved
```

Supply the body with `:= by` and inspect the goal. Try `#eval (Budget.create 100).available` in the editor to run a concrete example. Use `lake build` to check your general proof. Bring the definition, proof, and any Lean error or open goal back for review before moving to reservations.

<details>
<summary>Hint for the proof</summary>

Unfold the two definitions on paper and look at the zeros. The tactic `rfl` proves an equality when both sides reduce to the same expression.

</details>

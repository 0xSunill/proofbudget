# ProofBudget

ProofBudget is a Lean 4 accounting model for a fixed budget of tokens, API credits, or cents. The library defines a budget snapshot and proves a bound on its reserved and spent balances. Reservation operations and a Rust SDK are planned.

## How a reservation works

Two workers can read the same balance before either records a claim. A reservation must check the balance and record the claim atomically if both workers share the budget.

In the proposed model, an AI agent reserves 30,000 tokens before making a model call. With that hold outstanding, a second worker requesting 80,000 would be refused. When the first call uses 18,000, settlement charges those units and returns the other 12,000 to the pool.

| Event | Available | Reserved | Spent | Total |
| --- | ---: | ---: | ---: | ---: |
| Start | 100,000 | 0 | 0 | 100,000 |
| Reserve 30,000 | 70,000 | 30,000 | 0 | 100,000 |
| Reject request for 80,000 | 70,000 | 30,000 | 0 | 100,000 |
| Settle 18,000 | 82,000 | 0 | 18,000 | 100,000 |

The same accounting applies to API quota held for in-flight requests and cash held for open trading orders. The caller or external service must enforce the limit on actual consumption.

## What is verified

All four fields are natural numbers. A snapshot is *conserved* when `available + reserved + spent = total`. Given this equation, Lean proves `reserved + spent ≤ total`. The caller supplies the conservation proof. [Lean model and theorem](lean/ProofBudget/Budget.lean)

Ordinary transitions must also preserve `total_before = total_after`. Adding the same amount to `reserved` and `total` would keep the snapshot balanced while increasing the allocation. Initialization, transition preservation, reservation identity, and concurrent access are open work. [Verification specification](docs/verification.md)

## Quick start

Install Elan, Lean’s toolchain manager, and run the following from the repository root. Elan selects the version in `lean/lean-toolchain` and downloads it on first use. [Lean installation guide](https://lean-lang.org/install/)

```sh
cd lean
lake build
lake lean Verify.lean
```

## Architecture and proposed Rust API

The accounting model lives in Lean, where its transitions and their proofs will be developed. The proposed Rust SDK would handle application integration, synchronization, error handling, and efficient execution. To claim the model’s guarantees, the SDK would need to call the verified operations or establish that each Rust operation refines its Lean counterpart.

This sketch illustrates the intended API. There is no Rust crate yet.

```rust
let budget = Budget::new(100_000);
let hold = budget.reserve(30_000)?;
budget.settle(hold, 18_000)?;
let state = budget.snapshot(); // 82,000 available, 0 reserved, 18,000 spent
```

## Roadmap

1. **Phase 1 · Snapshots.** Review `Budget.create` and its conservation proof, then finish the Lean fundamentals exercises. [Phase 1 lesson](docs/phase-1.md#your-first-change)
2. **Verified transitions.** Define reserve, settle, and release. Prove conservation, fixed allocation, bounds, and rejection safety.
3. **Reservation lifecycle.** Track individual holds, rule out duplicate settlement, and prove replay properties.
4. **Rust integration.** Evaluate interoperation or refinement, then build and test the SDK and its concurrency boundary.
5. **Developer experience.** Add usage examples and crate documentation before publishing the SDK.
6. **Later candidates.** Evaluate hierarchical and multi-resource budgets, persistence, crash recovery, distributed accounting, and language bindings after the core is complete.

## Contributing

Run the quick-start checks before submitting a change. For a new guarantee, state its assumptions and update the verification specification alongside the proof. Open an issue before changing accounting semantics or the integration architecture.

## License

Copyright © 2026 Sunil Reddy. Distributed under the [MIT License](LICENSE).

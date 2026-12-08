# ProofBudget

**Mathematical guarantees for resource accounting.**

A resource accounting project for AI agents, APIs, and financial infrastructure. Development starts with a Lean 4 model and targets a Rust SDK.

![Status](https://img.shields.io/badge/status-early_development-orange)
![Rust](https://img.shields.io/badge/Rust-systems-orange)
![Lean 4](https://img.shields.io/badge/Lean_4-formal_verification-blue)
![License](https://img.shields.io/badge/license-MIT-green)

Start with the [hands-on Lean lesson](docs/phase-1.md) to build the project and work through the first budget theorem.

## Overview

Modern applications increasingly rely on autonomous agents, concurrent workers, distributed services, and resource-constrained execution.

Managing shared budgets correctly across these systems is difficult.

Traditional resource accounting relies heavily on runtime validation, synchronization mechanisms, and testing. While essential, these approaches alone do not mathematically establish that accounting invariants hold for every valid state transition.

ProofBudget explores a different approach: combining Rust's systems programming capabilities with Lean 4's machine-checked mathematical proofs.

The goal is to provide reusable resource accounting primitives with explicitly defined and formally verified guarantees.

## The Problem

Consider three autonomous workers sharing a $100 budget.

Each worker independently requests $50 worth of resources.

Without atomic reservations, multiple workers may observe the same available balance and proceed simultaneously, resulting in $150 of total exposure against a $100 budget.

Similar problems occur in:

- AI agent spending
- LLM token consumption
- API usage quotas
- Cloud resource allocation
- Financial order execution
- Multi-tenant applications

ProofBudget aims to address these problems through reservation-based accounting, explicit state transitions, and formally specified invariants.

## Core Invariant

```text
available + reserved + spent = total
```



Every successful accounting operation must preserve this invariant.

Invalid operations must leave the accounting state unchanged.

## Accounting Model

```text
                      Total Budget
                           |
                           v
                     +-----------+
                     | Available |
                     +-----------+
                           |
                        Reserve
                           |
                           v
                     +-----------+
                     | Reserved  |
                     +-----------+
                       /       \
                  Settle       Release
                    /             \
                   v               v
              +---------+    +-----------+
              |  Spent  |    | Available |
              +---------+    +-----------+
```

Resources are reserved before execution, settled against actual consumption, and released when no longer required.

External operations are responsible for respecting their allocated resource limits.

## Design Goals

- **Correctness:** Establish meaningful accounting invariants through machine-checked mathematical proofs.
- **Safety:** Prevent invalid reservations, duplicate settlements, and inconsistent accounting states.
- **Performance:** Provide efficient resource management primitives suitable for systems programming.
- **Composability:** Support different applications and resource types without domain-specific dependencies.
- **Accessibility:** Allow developers to use verified accounting primitives without learning Lean.
- **Transparency:** Explicitly document assumptions, verification scope, and unverified system boundaries.

## Intended API

The following illustrates the proposed Rust interface:

```rust
use proofbudget::Budget;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let budget = Budget::new(100_000);

    // Reserve 30,000 resource units.
    let reservation = budget.reserve(30_000)?;

    // Settle 18,000 consumed units.
    budget.settle(reservation, 18_000)?;

    // The remaining 12,000 reserved units are released.
    println!("{:?}", budget.snapshot());

    Ok(())
}
```

Expected accounting state:

```text
Total:       100000
Available:    82000
Reserved:         0
Spent:        18000
```

This API is illustrative and subject to change during development.

## Formal Verification

ProofBudget uses Lean 4 to define its accounting model and establish properties about resource state transitions.

The initial verification targets include:

| Property | Intended guarantee | Status |
|---|---|---|
| Budget conservation | Accounting operations preserve total resources | Planned |
| No overspending | Accepted reservations and spending remain within the budget | Planned |
| Bounded reservations | Reservations cannot exceed available resources | Planned |
| Bounded settlement | Settlement cannot exceed its reservation | Planned |
| Single settlement | A reservation cannot be settled twice | Planned |
| Bounded release | Released resources cannot exceed reserved resources | Planned |
| Rejection safety | Invalid operations leave state unchanged | Planned |
| Deterministic replay | Identical event sequences produce identical states | Planned |

The project aims to complete proofs without unfinished `sorry` declarations or unjustified assumptions.

## Architecture

```text
            Applications / AI Agents
                       |
                       v
                Rust Interface
                       |
                       v
            +----------------------+
            | Resource Accounting  |
            |        Core          |
            +----------------------+
                       |
                       v
            +----------------------+
            | Lean 4 Model        |
            | Specifications       |
            | Machine-checked     |
            | Proofs              |
            +----------------------+
```

### Lean 4

Responsible for:

- Executable accounting specifications
- Valid state definitions
- Resource state transitions
- Reservation lifecycle rules
- Mathematical correctness proofs

### Rust

Responsible for:

- Developer-facing interfaces
- Integration with the verified core
- Concurrency management
- Error handling
- Serialization
- Application integration
- Performance benchmarks

The integration strategy will be evaluated during development to avoid incorrectly assuming that a separate Rust implementation inherits the guarantees of the Lean model.

## Potential Use Cases

### AI Agents

Allocate spending or token budgets across autonomous agents and their child workers.

### API Infrastructure

Manage shared API quotas, reservations, and resource consumption across concurrent requests.

### Trading Infrastructure

Reserve available capital for open orders and reconcile resources following execution or cancellation.

### Cloud Infrastructure

Allocate computational resources across workers and services.

### Multi-tenant Applications

Enforce independent resource budgets across users, organizations, and workloads.

## Proposed Repository Structure

```text
proofbudget/
├── lean/
│   ├── ProofBudget/
│   │   ├── Types.lean
│   │   ├── Budget.lean
│   │   ├── Reservation.lean
│   │   ├── Settlement.lean
│   │   ├── Invariants.lean
│   │   └── Proofs.lean
│   ├── ProofBudget.lean
│   ├── lakefile.toml
│   └── lean-toolchain
├── crates/
│   └── proofbudget/
├── examples/
├── tests/
├── benches/
├── docs/
├── .github/
│   └── workflows/
├── Cargo.toml
├── LICENSE
└── README.md
```

## Roadmap

### Phase 1 — Lean Fundamentals

- [x] Initialize the Lean 4 library
- [x] Define a budget snapshot and its conservation predicate
- [ ] Review the learner's budget creation function and conservation proof
- [ ] Practice inductive types, pattern matching, and induction on budget examples

### Phase 2 — Verified Accounting Core

- [ ] Resource reservation
- [ ] Resource settlement
- [ ] Release and cancellation
- [ ] Conservation and bounds for accepted transitions

### Phase 3 — Reservation Lifecycle

- [ ] Unique reservation identifiers
- [ ] Duplicate settlement protection
- [ ] Deterministic event replay
- [ ] Machine-checked lifecycle proofs

### Phase 4 — Rust Integration

- [ ] Evaluate Lean–Rust interoperability
- [ ] Rust SDK
- [ ] Thread-safe accounting
- [ ] Property-based testing
- [ ] Integration testing
- [ ] Performance benchmarks

### Phase 5 — Developer Experience

- [ ] Automated proof verification in CI
- [ ] Documentation
- [ ] AI agent example
- [ ] Trading infrastructure example
- [ ] Publish initial Rust crate

### Phase 6 — Advanced Infrastructure

- [ ] Hierarchical budgets
- [ ] Multi-resource accounting
- [ ] Persistent reservations
- [ ] Crash recovery
- [ ] PostgreSQL integration
- [ ] Distributed resource management
- [ ] Python and TypeScript bindings

## Verification Boundaries

Formal verification is not a blanket guarantee of system correctness.

ProofBudget distinguishes between:

- Machine-checked mathematical properties
- Tested implementation behavior
- Trusted components
- External system assumptions
- Unverified integration boundaries

Database transactions, distributed synchronization, external resource consumption, and runtime failures require additional verification or validation.

A proof about the accounting model does not automatically prove the correctness of every system integrating with it.

## Project Status

### Phase 1 development record

| Item | Current state |
|---|---|
| Implemented | Single-budget snapshots with four natural-number fields and the `Budget.Conserved` predicate. |
| Machine-checked | `Budget.reserved_add_spent_le_total` derives `reserved + spent ≤ total` from conservation of a snapshot. Checked with Lean 4.36.0. `#print axioms` reports zero axioms. |
| Examples checked | For the lesson's two 100-unit snapshots, Lean evaluated reserved plus spent to 60 and 120 respectively. The first satisfies conservation and the second violates it. |
| Assumptions and trust | All fields count the same unit. The caller of the theorem supplies the conservation premise. Proof checking trusts the Lean kernel and the integrity of the installed toolchain and its imported environment. Executing code also relies on the compiler and runtime. |
| Integration decision | Work directly in Lean during the model phase. A future Rust SDK could call the same functions through FFI, with separate checks for data conversion, ownership, and concurrency. An independent Rust implementation would need its own refinement argument to inherit the Lean guarantees. |
| Open problems | Establish conservation from initialization through each transition. Define reservation identity and settlement. Establish atomicity at the concurrency boundary and enforce usage limits at the external service. |
| Next review | Implement `Budget.create` and prove it establishes conservation for every initial allocation. See the [Phase 1 exercise](docs/phase-1.md#your-first-change). |

## Related Work

ProofBudget draws inspiration from ongoing work in formal verification, systems programming, and resource management:

- [Lean 4](https://github.com/leanprover/lean4)
- [Google Anneal](https://github.com/google/anneal)
- [Aeneas](https://github.com/AeneasVerif/aeneas)
- [Charon](https://github.com/AeneasVerif/charon)
- [Mathlib](https://github.com/leanprover-community/mathlib4)
- [Governor](https://github.com/boinkor-net/governor)
- [Lean Directory](https://github.com/kaylum54/lean-directory)

## Contributing

Contributions, architectural discussions, mathematical insights, and feedback are welcome.

Particularly interesting areas include:

- Formal verification
- Mathematical modeling
- Rust systems programming
- Concurrent resource accounting
- Distributed systems
- Performance optimization

Open an issue before introducing substantial architectural changes.

## License

Planned release under the MIT License.

---

*Correctness should be more than an assumption.*

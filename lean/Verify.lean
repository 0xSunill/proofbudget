import Lean
import ProofBudget

/-- info: 'ProofBudget.Budget.reserved_add_spent_le_total' does not depend on any axioms -/
#guard_msgs in
#print axioms ProofBudget.Budget.reserved_add_spent_le_total

open Lean in
run_cmd
  let env ← getEnv
  let checkModule := fun (moduleName : Name) => do
    let some idx := env.getModuleIdx? moduleName
      | throwError "{moduleName} is missing from the imports of ProofBudget.lean"
    for name in env.header.moduleData[idx]!.constNames do
      -- Lean uses propositional extensionality in generated constructor equality lemmas.
      let unexpected := (← collectAxioms name).filter (· != ``propext)
      unless unexpected.isEmpty do
        throwError "{name} depends on unauthorized axioms {unexpected}"
  checkModule `ProofBudget
  forEachModuleInDir "ProofBudget" fun suffix => checkModule (`ProofBudget ++ suffix)

namespace ProofBudget

/-- A snapshot of a single budget. Every field counts units of the same resource. -/
structure Budget where
  total : Nat
  available : Nat
  reserved : Nat
  spent : Nat

/-- The entire allocation is accounted for across the three balances. -/
def Budget.Conserved (b : Budget) : Prop :=
  b.available + b.reserved + b.spent = b.total

/-- In a conserved snapshot, commitments and actual spending fit within the allocation. -/
theorem Budget.reserved_add_spent_le_total (b : Budget) (h : b.Conserved) :
    b.reserved + b.spent ≤ b.total := by
  calc
    b.reserved + b.spent ≤ b.available + (b.reserved + b.spent) :=
      Nat.le_add_left (b.reserved + b.spent) b.available
    _ = b.total := by
      rw [← Nat.add_assoc]
      exact h

end ProofBudget

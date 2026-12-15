-- =====================================================================
-- 11 · Engineering arithmetic WITHOUT Mathlib: Rat + grind
-- =====================================================================
-- Core Lean ships with:
--   Rat      exact rationals: 0.9, 355/113, ... (no rounding, unlike Float)
--   omega    linear arithmetic over Nat / Int
--   grind    automation that also does LINEAR arithmetic over Rat
--   decide   evaluate a decidable fact (checkers!)
-- It does NOT have: ℝ, sqrt, log, exp, convexity, linarith, nlinarith,
-- field_simp, positivity. So:
--   * linear goals          → grind does them
--   * multiply/divide goals → you apply a named lemma, then grind
--   * sqrt / roots          → state the clause WITHOUT the root (square
--                             both sides); your rewrites R3, R4 do this
-- Engineering inputs are decimals anyway, and decimals are rationals.

#eval (0.9 : Rat) * 355        -- (639 : Rat)/2  — exact
#eval (1/3 : Rat) + 1/6        -- (1 : Rat)/2

-- ---- grind: linear facts over Rat --------------------------------------
example (x y : Rat) (h1 : 0 < x) (h2 : x ≤ y) : x / 2 < y := by grind
example (a b c : Rat) (h1 : a ≤ b) (h2 : b < c) : a + 1 < c + 1 := by grind

-- ---- Nonlinear: find the lemma, then grind --------------------------------
-- The core lemmas you'll use most (try #check on each):
#check @Rat.mul_pos                     -- 0 < a → 0 < b → 0 < a * b
#check @Rat.mul_le_mul_of_nonneg_right  -- a ≤ b → 0 ≤ c → a * c ≤ b * c
#check @Rat.mul_lt_mul_of_pos_right     -- a < b → 0 < c → a * c < b * c
#check @Rat.div_mul_cancel              -- b ≠ 0 → a / b * b = a
#check @Rat.mul_div_cancel              -- b ≠ 0 → a * b / b = a
-- Find more:  #check @Rat.  then let VS Code autocomplete, or search
-- for names with `exact?`-style guessing: Rat.<op>_<rel>_<op>_of_<hyp>.

-- ---- Your thesis rewrite R1, proved with no Mathlib ----------------------
-- Thesis (CDE/Clauses/Interaction.lean, over ℝ with Mathlib):
--   M ≤ C * (1 - P)  ↔  M / C + P ≤ 1       (for C > 0)
theorem le_mul_one_sub_iff (M C P : Rat) (hC : 0 < C) :
    M ≤ C * (1 - P) ↔ M / C + P ≤ 1 := by
  have hc : C ≠ 0 := by grind
  have key : M / C * C = M := Rat.div_mul_cancel hc
  constructor
  · intro h
    -- by contradiction: if M/C > 1 - P, multiply by C > 0
    exact Decidable.byContradiction fun _ => by
      have hlt : 1 - P < M / C := by grind
      have := Rat.mul_lt_mul_of_pos_right hlt hC
      grind
  · intro h
    have hle : M / C ≤ 1 - P := by grind
    have := Rat.mul_le_mul_of_nonneg_right hle (by grind : (0 : Rat) ≤ C)
    grind

-- The clause version: φ > 0, Ms > 0 ⇒ positive scale φ * Ms.
theorem ratio_rearrangement (M N φ Ms Ns : Rat) (hφ : 0 < φ) (hMs : 0 < Ms) :
    M ≤ φ * Ms * (1 - N / (φ * Ns)) ↔ M / (φ * Ms) + N / (φ * Ns) ≤ 1 :=
  le_mul_one_sub_iff M (φ * Ms) (N / (φ * Ns)) (Rat.mul_pos hφ hMs)

-- ---- Clauses with square roots, without sqrt ------------------------------
-- A clause  D ≤ √A  (with D ≥ 0) says the same as  D * D ≤ A.
-- So the SPEC is written root-free, and stays exactly checkable on Rat.
def RootClause (D A : Rat) : Prop := 0 ≤ D ∧ D * D ≤ A

instance (D A : Rat) : Decidable (RootClause D A) := by
  unfold RootClause; infer_instance

#eval decide (RootClause 3 10)   -- true:  3 ≤ √10
#eval decide (RootClause 4 10)   -- false: 4 > √10

-- ---- A Rat checker with a tolerance (as in AS4100/Checker) ---------------
-- Solver claims capacity `c`; accept if c ≤ (1 + tol) * true capacity.
def CapOk (claimed exact tol : Rat) : Prop := claimed ≤ (1 + tol) * exact

instance (c e t : Rat) : Decidable (CapOk c e t) := by unfold CapOk; infer_instance

def capCheck (c e t : Rat) : Bool := decide (CapOk c e t)

theorem capCheck_sound {c e t : Rat} (h : capCheck c e t = true) : CapOk c e t :=
  of_decide_eq_true h

#eval capCheck 101.5 100 0.02    -- true  (within 2 %)
#eval capCheck 103 100 0.02      -- false

-- EXERCISE 1: (lemma + grind)
example (a b : Rat) (ha : 0 < a) (hb : 0 < b) : 0 < a * b + a := by
  sorry
-- EXERCISE 2: tightening the tolerance never turns a fail into a pass.
theorem capOk_mono_tol {c e t₁ t₂ : Rat} (he : 0 ≤ e) (ht : t₁ ≤ t₂)
    (h : CapOk c e t₁) : CapOk c e t₂ := by
  sorry   -- hint: unfold, Rat.mul_le_mul_of_nonneg_right, grind
-- EXERCISE 3: R2 complement variable: effective depth d + cover ≤ D is
--             linear — prove  d + cover ≤ D ↔ d ≤ D - cover  with grind.
-- EXERCISE 4: Redo lesson 10 with Rat instead of Nat: real decimal loads
--             and spans, demand w * L * L / 8 ≤ φMs, no "multiply by 8".

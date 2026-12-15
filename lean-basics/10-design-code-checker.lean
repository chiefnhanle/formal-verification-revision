-- =====================================================================
-- 10 · Capstone: a design clause, a checker, and a kernel-checked design
-- =====================================================================
-- This is the pattern your thesis uses (proofs/AS4100/Checker), shrunk
-- to core Lean so you can build every piece yourself:
--
--   SPEC      the clause as a Prop over real quantities
--   CHECKER   an executable Bool function a solver/Claude can call
--   SOUNDNESS theorem: checker says pass → the spec holds
--   GOAL      "∃ a design in the catalogue that complies"
--   SOLUTION  anyone (an optimiser, an LLM) proposes a witness;
--             the Lean kernel checks it. The proposer is never trusted.
--
-- Simplifications vs the thesis: Nat with fixed units instead of ℝ/ℚ,
-- a made-up section table, one bending clause. In the thesis the spec
-- is over ℝ (Mathlib) and the checker runs on ℚ, linked by casts.
namespace Lesson10

-- ---- Data ------------------------------------------------------------
-- Units: load w in N/mm (= kN/m), span L in mm, capacity in N·mm.
structure Section where
  name     : String
  phiMs    : Nat      -- design section moment capacity φMs
  deriving Repr, DecidableEq

-- A pretend catalogue (NOT real section properties).
def catalogue : List Section :=
  [ ⟨"S150", 30000000⟩,
    ⟨"S200", 60000000⟩,
    ⟨"S250", 110000000⟩,
    ⟨"S310", 180000000⟩ ]

-- ---- SPEC: simply supported beam, uniform load -------------------------
-- Demand M* = w L² / 8. To stay in Nat (no division), multiply through
-- by 8: the clause  M* ≤ φMs  becomes  w · L² ≤ 8 · φMs.
-- (Same move as the thesis's "denominator clearing", rewrite R8.)
def Complies (w L : Nat) (s : Section) : Prop :=
  w * L * L ≤ 8 * s.phiMs

-- ---- CHECKER -----------------------------------------------------------
-- `≤` on Nat is decidable, so Lean can turn the Prop into a Bool.
instance (w L : Nat) (s : Section) : Decidable (Complies w L s) := by
  unfold Complies; infer_instance

def check (w L : Nat) (s : Section) : Bool := decide (Complies w L s)

#eval check 10 6000 ⟨"S250", 110000000⟩   -- 10·6000² = 3.6e8 ≤ 8.8e8 → true
#eval check 30 6000 ⟨"S150", 30000000⟩    -- 1.08e9 > 2.4e8 → false

-- ---- SOUNDNESS ---------------------------------------------------------
theorem check_sound {w L : Nat} {s : Section} (h : check w L s = true) :
    Complies w L s :=
  of_decide_eq_true h

-- ---- A "solver": pick the first (lightest) section that passes --------
def pick (w L : Nat) : Option Section :=
  catalogue.find? (fun s => check w L s)

#eval pick 10 6000      -- some S200
#eval pick 60 9000      -- none: nothing in the catalogue works

-- ---- GOAL and a kernel-checked SOLUTION -------------------------------
-- The design goal, stated formally:
def Goal (w L : Nat) : Prop := ∃ s ∈ catalogue, Complies w L s

-- A solution is a witness + a proof. Here `decide` makes the kernel
-- evaluate the arithmetic. If the witness were wrong, this would not
-- compile — no matter who (or what) proposed it.
theorem goal_10kN_6m : Goal 10 6000 :=
  ⟨⟨"S200", 60000000⟩, by decide, by decide⟩

-- ---- A PROPERTY OF THE CODE ITSELF ------------------------------------
-- "More load never turns a fail into a pass" (thesis proposal, C3).
-- Contrapositive form: if it passes under a bigger load, it passes
-- under any smaller one.
theorem complies_antitone_load {w₁ w₂ L : Nat} {s : Section}
    (hw : w₁ ≤ w₂) (h : Complies w₂ L s) : Complies w₁ L s := by
  unfold Complies at *
  have : w₁ * L * L ≤ w₂ * L * L :=
    Nat.mul_le_mul_right L (Nat.mul_le_mul_right L hw)
  omega

-- EXERCISE 1: Same property for span: a shorter beam never fails if a
--             longer one passes. (Hint: Nat.mul_le_mul, twice.)
theorem complies_antitone_span {w L₁ L₂ : Nat} {s : Section}
    (hL : L₁ ≤ L₂) (h : Complies w L₂ s) : Complies w L₁ s := by
  sorry

-- EXERCISE 2: The solver is sound: whatever `pick` returns is in the
--             catalogue and complies. (Hints: List.find?_some,
--             List.mem_of_find?_eq_some, check_sound.)
theorem pick_sound {w L : Nat} {s : Section} (h : pick w L = some s) :
    s ∈ catalogue ∧ Complies w L s := by
  sorry

-- EXERCISE 3: Prove `Goal 20 8000` by giving a witness. Which sections
--             work? Try the wrong one first and read the error.

-- EXERCISE 4: Add a second clause (e.g. a deflection-style limit
--             `w * L*L*L*L ≤ k * s.stiffness` with a new field) and make
--             `Complies` the conjunction of both. Re-prove everything.
--             Notice which proofs break and why — that is RQ1/RQ2 of your
--             proposal in miniature.

-- EXERCISE 5: Prove the goal is IMPOSSIBLE for w = 60, L = 9000:
theorem no_design : ¬ Goal 60 9000 := by
  sorry   -- hint: `unfold Goal Complies catalogue; decide` or simp

end Lesson10

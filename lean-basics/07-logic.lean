-- =====================================================================
-- 07 · Logic: and, or, not, iff, for all, exists
-- =====================================================================
-- Symbols (type the backslash code in VS Code):
--   ∧ \and    ∨ \or    ¬ \not    ↔ \iff    ∀ \forall    ∃ \exists
--
-- Each connective is just an inductive type, and each one comes with
-- a way to BUILD it (when it's the goal) and a way to USE it (when it's
-- a hypothesis). Learn both directions for each.

variable (P Q R : Prop)   -- makes P Q R available in every theorem below

-- ---- AND: P ∧ Q -------------------------------------------------------
-- Build: `constructor` splits into two goals (P, then Q).
-- Use:   `obtain ⟨hp, hq⟩ := h`  (or h.1 / h.2, h.left / h.right)
example (hp : P) (hq : Q) : P ∧ Q := by
  constructor
  · exact hp      -- `·` focuses on one goal (\. )
  · exact hq

example (h : P ∧ Q) : Q ∧ P := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩  -- ⟨ ⟩ builds a pair, in term mode

-- Haskell analogy: P ∧ Q is the pair type (P, Q).

-- ---- OR: P ∨ Q --------------------------------------------------------
-- Build: `left` (prove P) or `right` (prove Q).
-- Use:   `cases h with | inl hp => ... | inr hq => ...`
--        or the shorter `rcases h with hp | hq`.
example (hq : Q) : P ∨ Q := by
  right
  exact hq

example (h : P ∨ Q) : Q ∨ P := by
  rcases h with hp | hq
  · right; exact hp
  · left; exact hq

-- Haskell analogy: P ∨ Q is `Either P Q`; rcases is a `case` on it.

-- ---- NOT: ¬P ----------------------------------------------------------
-- ¬P is DEFINED as P → False. So: to prove ¬P, `intro hp` and derive
-- False. `False` has no constructors, so from h : False, `contradiction`
-- (or `exact absurd ...`) finishes any goal.
example (hp : P) : ¬¬P := by
  intro hnp       -- hnp : ¬P, goal False
  exact hnp hp    -- apply ¬P (a function) to P

example (hp : P) (hnp : ¬P) : Q := by
  contradiction

-- ---- IFF: P ↔ Q -------------------------------------------------------
-- It's (P → Q) ∧ (Q → P). Build with `constructor`.
example : P ∧ Q ↔ Q ∧ P := by
  constructor
  · intro ⟨hp, hq⟩   -- intro can destructure directly
    exact ⟨hq, hp⟩
  · intro ⟨hq, hp⟩
    exact ⟨hp, hq⟩

-- An iff can be used with rw, like an equation between propositions.

-- ---- FOR ALL: ∀ x, P x ------------------------------------------------
-- Build: `intro x`.  Use: apply it to a value, e.g. `h 5`.
example : ∀ n : Nat, n + 0 = n := by
  intro n
  rfl

example (h : ∀ n : Nat, n ≤ 10) : 3 ≤ 10 := h 3

-- ---- EXISTS: ∃ x, P x -------------------------------------------------
-- Build: `exact ⟨witness, proof⟩`, or `refine ⟨witness, ?_⟩` / `exists w`.
-- Use:   `obtain ⟨x, hx⟩ := h`.
example : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩

example : ∃ n : Nat, n > 100 := by
  exists 101

example (h : ∃ n : Nat, n > 5) : ∃ m : Nat, m > 4 := by
  obtain ⟨n, hn⟩ := h
  exact ⟨n, by omega⟩

-- ---- Cheat sheet ------------------------------------------------------
--            goal (build)              hypothesis h (use)
--   P ∧ Q    constructor / ⟨_, _⟩      obtain ⟨hp, hq⟩ := h
--   P ∨ Q    left / right              rcases h with hp | hq
--   P → Q    intro hp                  apply h / h hp
--   ¬P       intro hp (goal: False)    h hp : False / contradiction
--   P ↔ Q    constructor               rw [h] / h.mp / h.mpr
--   ∀ x, P   intro x                   h a
--   ∃ x, P   ⟨w, proof⟩ / exists w     obtain ⟨x, hx⟩ := h

-- EXERCISE 1:
example : P ∧ (Q ∨ R) → (P ∧ Q) ∨ (P ∧ R) := by
  sorry
-- EXERCISE 2:
example : (P → Q) → (¬Q → ¬P) := by
  sorry
-- EXERCISE 3:
example : ∃ n : Nat, n + n = 10 ∧ n > 2 := by
  sorry
-- EXERCISE 4:
example (f : Nat → Nat) (h : ∀ x, f x = x + 1) : ∃ y, f y = 5 := by
  sorry

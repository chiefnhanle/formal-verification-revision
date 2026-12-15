-- =====================================================================
-- 06 · Tactics: proving step by step
-- =====================================================================
-- A tactic proof starts with `by`. At each step Lean shows:
--
--     h₁ : something      ← hypotheses you HAVE (the context)
--     ⊢ goal              ← what you still NEED to prove
--
-- Each tactic transforms the goal until nothing is left.
-- OPEN THIS FILE IN VS CODE and click through each line to watch the
-- goal change. That is the single most important habit in Lean.

-- ---- intro: move a hypothesis from the goal into the context ---------
-- Goal `P → Q` becomes: have `hp : P`, prove `Q`.
example (P Q : Prop) (hq : Q) : P → Q := by
  intro hp        -- context: hp : P, hq : Q    goal: ⊢ Q
  exact hq        -- exact: "here is exactly the thing you want"

-- ---- apply: work backwards -------------------------------------------
-- If goal is Q and you have h : P → Q, `apply h` changes the goal to P.
example (P Q R : Prop) (hpq : P → Q) (hqr : Q → R) : P → R := by
  intro hp        -- ⊢ R
  apply hqr       -- ⊢ Q
  apply hpq       -- ⊢ P
  exact hp

-- ---- rfl, decide -----------------------------------------------------
example : 5 + 5 = 10 := by rfl
example : 17 % 5 = 2 := by decide

-- ---- rw: rewrite using an equation -----------------------------------
-- If h : a = b, `rw [h]` replaces every a in the goal with b.
-- This is the "substitute equals for equals" from your Haskell lesson 12.
example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a = c := by
  rw [h1]         -- ⊢ b = c
  rw [h2]         -- ⊢ c = c, which rw closes automatically with rfl

-- `rw [← h]` rewrites right-to-left (b becomes a). (\l for ←)
example (a b : Nat) (h : a = b) : b + 1 = a + 1 := by
  rw [← h]

-- You can rewrite with library lemmas too:
#check Nat.add_comm      -- Nat.add_comm (n m : Nat) : n + m = m + n
example (x y : Nat) : x + y + 0 = y + x := by
  rw [Nat.add_zero]      -- ⊢ x + y = y + x
  rw [Nat.add_comm]

-- ---- Unfolding your own definitions ----------------------------------
def double (n : Nat) : Nat := n + n

example (n : Nat) : double n = 2 * n := by
  unfold double          -- ⊢ n + n = 2 * n
  omega                  -- omega: solves linear arithmetic over Nat/Int

-- ---- simp: the automatic simplifier -----------------------------------
-- simp rewrites with hundreds of known lemmas. Great for tidy-up goals.
example (xs : List Nat) : xs ++ [] = xs := by simp
example (x : Nat) : (x + 0) * 1 = x := by simp
-- You can hand it extra facts or definitions: simp [double]
example (n : Nat) : double n + 0 = n + n := by simp [double]

-- ---- omega: arithmetic autopilot --------------------------------------
-- Proves goals made of +, -, *constant, <, ≤, = over Nat and Int.
example (a b : Nat) (h : a < b) : a + 1 ≤ b := by omega
example (n : Nat) : n - 5 ≤ n := by omega

-- ---- have: prove an intermediate fact ----------------------------------
example (a b : Nat) (h : a = b) : a + a = 2 * b := by
  have h2 : a + a = b + b := by rw [h]
  rw [h2]
  omega

-- ---- Tactic summary ---------------------------------------------------
--   intro h      goal P → Q   ⟹  get h : P, goal Q
--   exact e      close goal with term e
--   apply h      h : P → Q, goal Q  ⟹  goal P
--   rfl          close a = a
--   decide       close a decidable closed fact by computing
--   rw [h]       rewrite with equation h (← for reverse)
--   unfold f     replace f by its definition
--   simp         simplify with known lemmas
--   omega        linear arithmetic
--   have h : P := by ...   add a proved fact to the context

-- EXERCISE 1:
example (P Q R : Prop) (hp : P) (hpq : P → Q) (hqr : Q → R) : R := by
  sorry
-- EXERCISE 2: (use rw twice)
example (a b c : Nat) (h1 : a = b + 1) (h2 : b = c) : a = c + 1 := by
  sorry
-- EXERCISE 3: (unfold, then omega)
def triple (n : Nat) : Nat := n + n + n
example (n : Nat) : triple n = 3 * n := by
  sorry

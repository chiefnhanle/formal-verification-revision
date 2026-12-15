-- =====================================================================
-- 05 · Propositions as types: your first proofs
-- =====================================================================
-- THE key idea of Lean (the Curry–Howard correspondence):
--
--     a PROPOSITION is a TYPE,
--     a PROOF of it is a VALUE of that type.
--
-- `2 + 2 = 4` is a type (of sort `Prop`). Proving it means writing
-- down some value `h : 2 + 2 = 4`. If you can't build a value, you
-- don't have a proof. Lean's type checker IS the proof checker.

#check 2 + 2 = 4         -- 2 + 2 = 4 : Prop
#check 2 + 2 = 5         -- also a Prop! Stating it ≠ proving it.
#check Nat               -- Nat : Type
#check Prop              -- Prop : Type

-- ---- theorem: a named definition whose type is a Prop ----------------
-- `rfl` ("reflexivity") proves `a = a`. Lean computes both sides and
-- checks they are the same.
theorem two_plus_two : 2 + 2 = 4 := rfl

-- `example` is an anonymous theorem: handy for practice.
example : 10 * 10 = 100 := rfl
example : "ab" ++ "c" = "abc" := rfl
example : [1, 2] ++ [3] = [1, 2, 3] := rfl

-- Uncomment to see Lean refuse a false claim:
-- example : 2 + 2 = 5 := rfl

-- ---- Proofs about your own functions ---------------------------------
def double (n : Nat) : Nat := n + n

-- For a SPECIFIC input, Lean can just compute:
example : double 21 = 42 := rfl

-- For ALL inputs: `∀ n` (type `\forall`). A proof of `∀ n, P n` is a
-- FUNCTION that takes n and returns a proof of P n.
theorem double_eq (n : Nat) : double n = n + n := rfl
-- Here rfl works because `double n` unfolds to `n + n` by definition.

-- Using a theorem = calling a function:
#check double_eq 5       -- double_eq 5 : double 5 = 5 + 5

-- ---- Implication is a function type ----------------------------------
-- A proof of `P → Q` is a function turning a proof of P into one of Q.
-- (`P Q : Prop` are arbitrary propositions.)
theorem modus_ponens (P Q : Prop) (hp : P) (hpq : P → Q) : Q := hpq hp

theorem imp_self' (P : Prop) : P → P := fun hp => hp
-- Compare with Haskell:  id :: a -> a ;  id x = x
-- Same program! The proof of P → P is literally the identity function.

-- ---- Term mode vs tactic mode ----------------------------------------
-- Everything above is "term mode": we wrote the proof value directly.
-- For bigger proofs we use TACTIC mode: `by` followed by commands that
-- build the value step by step, while Lean shows you the GOAL.
example : 2 + 2 = 4 := by rfl
example : double 3 = 6 := by decide   -- decide: just compute a true/false fact

-- In VS Code, put your cursor after `by` and watch the Infoview: it
-- shows `⊢ 2 + 2 = 4` — the thing left to prove. Lesson 06 is all tactics.

-- EXERCISE 1: Prove `example : 3 * 7 = 21 := ...` with rfl.
-- EXERCISE 2: Prove, in term mode (a `fun`):
theorem chain (P Q R : Prop) : (P → Q) → (Q → R) → (P → R) := sorry
--             What Haskell function has this type?
-- EXERCISE 3: Prove `theorem const' (P Q : Prop) : P → Q → P`.
theorem const' (P Q : Prop) : P → Q → P := sorry

-- =====================================================================
-- 08 · Proof by induction — your Haskell lesson 12, machine-checked
-- =====================================================================
-- In haskell-basics/12-reasoning-about-code.hs you proved, ON PAPER:
--
--     myLength (append xs ys) = myLength xs + myLength ys
--
-- Paper proofs can hide mistakes. Here Lean checks every step.
namespace Lesson08

-- Same definitions, with the same equation labels.
def myLength {α : Type} : List α → Nat
  | []      => 0                       -- (L1)
  | _ :: xs => 1 + myLength xs         -- (L2)

def append {α : Type} : List α → List α → List α
  | [],      ys => ys                  -- (A1)
  | x :: xs, ys => x :: append xs ys   -- (A2)

def myMap {α β : Type} (f : α → β) : List α → List β
  | []      => []                      -- (M1)
  | x :: xs => f x :: myMap f xs       -- (M2)

-- Lean auto-generates the equations as lemmas, e.g. `myLength.eq_2`;
-- `simp [myLength]` / `rw [myLength]` uses them.

-- ---- The proof, step by step (compare with the paper version) --------
theorem length_append {α : Type} (xs ys : List α) :
    myLength (append xs ys) = myLength xs + myLength ys := by
  induction xs with
  | nil =>
    -- ⊢ myLength (append [] ys) = myLength [] + myLength ys
    rw [append]             -- by (A1)  ⊢ myLength ys = myLength [] + myLength ys
    rw [myLength]           -- by (L1)  ⊢ myLength ys = 0 + myLength ys
    omega                   -- arithmetic
  | cons x xs' ih =>
    -- ih : myLength (append xs' ys) = myLength xs' + myLength ys
    -- ⊢ myLength (append (x :: xs') ys) = myLength (x :: xs') + myLength ys
    rw [append]             -- by (A2)
    rw [myLength, myLength] -- by (L2), on both sides
    rw [ih]                 -- by IH
    omega                   -- associativity of +

-- `induction xs with` gives one case per constructor of List:
--   nil  — the base case, xs = []
--   cons — xs = x :: xs', and `ih` is the induction hypothesis for xs'.
-- Exactly the shape of your paper proof. Exactly the shape of the
-- recursive definition.

-- ---- The same proof, letting simp do the bookkeeping -----------------
theorem length_append' {α : Type} (xs ys : List α) :
    myLength (append xs ys) = myLength xs + myLength ys := by
  induction xs with
  | nil => simp [append, myLength]
  | cons x xs' ih => simp [append, myLength, ih]; omega

-- ---- Induction on Nat ------------------------------------------------
def sumTo : Nat → Nat
  | 0     => 0
  | n + 1 => (n + 1) + sumTo n

-- Gauss: 0 + 1 + ... + n = n(n+1)/2. Stated without division:
theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    -- ih : 2 * sumTo k = k * (k + 1)
    rw [sumTo]
    -- ⊢ 2 * (k + 1 + sumTo k) = (k + 1) * (k + 1 + 1)
    rw [Nat.mul_add, ih]
    -- now only arithmetic with multiplication of variables remains;
    -- omega can't do k*k, so expand by hand with ring-style lemmas:
    simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul]
    omega

-- ---- Don't confuse testing with proving ------------------------------
-- In Haskell you checked propLengthAppend on a few samples. That only
-- tells you it holds for THOSE samples. The theorem above holds for
-- EVERY list of EVERY type: infinitely many cases, one proof.

-- EXERCISE 1 (Haskell lesson 12, ex. 2):
theorem length_map {α β : Type} (f : α → β) (xs : List α) :
    myLength (myMap f xs) = myLength xs := by
  sorry

-- EXERCISE 2 (Haskell lesson 12, ex. 3): append is associative.
theorem append_assoc {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  sorry

-- EXERCISE 3 (Haskell lesson 12, ex. 1): map distributes over append.
theorem map_append {α β : Type} (f : α → β) (xs ys : List α) :
    myMap f (append xs ys) = append (myMap f xs) (myMap f ys) := by
  sorry

-- EXERCISE 4: append [] on the RIGHT. Why does this need induction
--             when `append [] ys = ys` didn't?
theorem append_nil {α : Type} (xs : List α) : append xs [] = xs := by
  sorry

end Lesson08

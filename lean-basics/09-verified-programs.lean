-- =====================================================================
-- 09 · Verifying programs: write a spec, prove the code meets it
-- =====================================================================
-- This is what formal verification IS:
--   1. write the program,
--   2. write a SPECIFICATION — a precise statement of what "correct"
--      means,
--   3. prove that the program satisfies the specification.
-- We'll do it for functions you already wrote in Haskell.
namespace Lesson09

-- ---- inRange (from your in_range.hs) ---------------------------------
def inRange (lo hi x : Nat) : Bool := lo ≤ x && x ≤ hi

-- Spec: inRange returns true EXACTLY when lo ≤ x ≤ hi.
theorem inRange_spec (lo hi x : Nat) :
    inRange lo hi x = true ↔ lo ≤ x ∧ x ≤ hi := by
  simp [inRange]

-- A consequence: nothing is in an empty range.
theorem inRange_empty (lo hi x : Nat) (h : hi < lo) :
    inRange lo hi x = false := by
  simp [inRange]
  omega

-- ---- maxOf3 (from your 04-control-flow.hs) ---------------------------
def maxOf3 (a b c : Nat) : Nat :=
  if a ≥ b ∧ a ≥ c then a
  else if b ≥ c then b
  else c

-- A correct "max" must satisfy TWO things. Missing either one gives a
-- wrong spec (think: what function satisfies only the first?).
--   (1) it is ≥ every input
--   (2) it is equal to one of the inputs
theorem maxOf3_ge (a b c : Nat) :
    maxOf3 a b c ≥ a ∧ maxOf3 a b c ≥ b ∧ maxOf3 a b c ≥ c := by
  unfold maxOf3
  split <;> (try split) <;> omega
-- `split` does a case split on an if-then-else in the goal.
-- `t1 <;> t2` runs t2 on EVERY goal produced by t1.

theorem maxOf3_is_input (a b c : Nat) :
    maxOf3 a b c = a ∨ maxOf3 a b c = b ∨ maxOf3 a b c = c := by
  unfold maxOf3
  split <;> (try split) <;> simp

-- ---- A sorting function and its spec ---------------------------------
def insert (x : Nat) : List Nat → List Nat
  | []      => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

def insertionSort : List Nat → List Nat
  | []      => []
  | x :: xs => insert x (insertionSort xs)

#eval insertionSort [5, 2, 9, 1, 5, 6]   -- [1, 2, 5, 5, 6, 9]

-- Part of the spec: sorting doesn't lose or invent elements (count).
theorem insert_length (x : Nat) (xs : List Nat) :
    (insert x xs).length = xs.length + 1 := by
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    unfold insert
    split
    · simp
    · simp [ih]

theorem insertionSort_length (xs : List Nat) :
    (insertionSort xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [insertionSort, insert_length, ih]

-- The other part: the output is sorted. Define "sorted" as a Prop:
inductive Sorted : List Nat → Prop where
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) :
      x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

-- An inductive PROP: its constructors are the rules for building a
-- proof that a list is sorted. Proving `Sorted (insertionSort xs)` is
-- the capstone exercise below — it's a real verification task.

-- EXERCISE 1: Prove fizzbuzz returns "FizzBuzz" for every multiple of 15.
def fizzbuzz (n : Nat) : String :=
  if n % 15 = 0 then "FizzBuzz"
  else if n % 3 = 0 then "Fizz"
  else if n % 5 = 0 then "Buzz"
  else toString n

theorem fizzbuzz_15 (k : Nat) : fizzbuzz (15 * k) = "FizzBuzz" := by
  sorry   -- hint: unfold, then simp; you may need a fact about %

-- EXERCISE 2: Write a function `myMin (a b : Nat) : Nat` and state +
--             prove a full spec for it (both parts, like maxOf3).

-- EXERCISE 3 (capstone, harder): prove insertionSort really sorts.
--   Step A: prove  Sorted xs → Sorted (insert x xs)
--           (induction on the Sorted proof: `induction h with ...`;
--            you will want a helper about what the head of insert is)
--   Step B: use A to prove  Sorted (insertionSort xs)  by induction on xs.
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  sorry

end Lesson09

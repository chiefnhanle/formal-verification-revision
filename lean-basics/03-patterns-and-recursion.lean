-- =====================================================================
-- 03 · Pattern matching and recursion
-- =====================================================================
-- We put our definitions in a `namespace` so they don't clash with
-- Lean's built-in ones (e.g. List.length). Inside, refer to them by
-- their short name; outside, as `Lesson03.myLength`.
namespace Lesson03

-- ---- Pattern matching with `match` -----------------------------------
-- Haskell:
--   myLength []       = 0
--   myLength (_ : xs) = 1 + myLength xs
def myLength {α : Type} : List α → Nat
  | []      => 0
  | _ :: xs => 1 + myLength xs

#eval myLength [10, 20, 30]   -- 3

-- Each equation starts with `|`. You can also write `match ... with`:
def isEmpty {α : Type} (xs : List α) : Bool :=
  match xs with
  | []     => true
  | _ :: _ => false

-- ---- Natural numbers are an inductive type too -----------------------
-- A Nat is either `0` or `n + 1` (the successor of n). Match on that:
def factorial : Nat → Nat
  | 0     => 1
  | n + 1 => (n + 1) * factorial n

#eval factorial 5             -- 120

def fib : Nat → Nat
  | 0     => 0
  | 1     => 1
  | n + 2 => fib n + fib (n + 1)

#eval fib 10                  -- 55

-- ---- Termination: the big difference from Haskell ---------------------
-- Haskell lets you write   loop x = loop x   — it just never returns.
-- Lean REJECTS that: every function must terminate.
--
-- Why? Later, functions appear inside proofs. A non-terminating
-- function could "prove" anything, so logic would be broken.
--
-- Lean checks termination automatically when each recursive call is on
-- a STRUCTURALLY smaller argument (xs is smaller than _ :: xs, n is
-- smaller than n + 1). That covers almost everything in this course.
--
-- Uncomment to see the error:
-- def loop (n : Nat) : Nat := loop n

-- ---- More list recursion ---------------------------------------------
def append {α : Type} : List α → List α → List α
  | [],      ys => ys
  | x :: xs, ys => x :: append xs ys

def myMap {α β : Type} (f : α → β) : List α → List β
  | []      => []
  | x :: xs => f x :: myMap f xs

def mySum : List Nat → Nat
  | []      => 0
  | x :: xs => x + mySum xs

#eval append [1, 2] [3, 4]          -- [1, 2, 3, 4]
#eval myMap (· + 1) [1, 2, 3]       -- [2, 3, 4]
#eval mySum [1, 2, 3, 4]            -- 10

-- These three are the SAME definitions as your Haskell lesson 12.
-- In lesson 08 we'll prove things about them, checked by Lean.

-- EXERCISE 1: myReverse : List α → List α   (use append)
def myReverse {α : Type} : List α → List α := sorry

-- EXERCISE 2: myFilter (p : α → Bool) : List α → List α
def myFilter {α : Type} (p : α → Bool) : List α → List α := sorry

-- EXERCISE 3: power (b e : Nat) : Nat, computing b^e by recursion on e.
def power (b : Nat) : Nat → Nat := sorry

end Lesson03

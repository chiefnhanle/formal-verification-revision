-- =====================================================================
-- 02 · Values, types and functions
-- =====================================================================

-- ---- Basic types -----------------------------------------------------
-- Nat     natural numbers 0, 1, 2, ... (no negatives! 3 - 5 = 0)
-- Int     integers
-- Float   floating point
-- Bool    true / false        (lowercase, unlike Haskell's True/False)
-- Char    'a'
-- String  "abc"

def answer : Nat := 42
def temperature : Int := -5
def isLeanFun : Bool := true

#eval answer
#eval (3 : Nat) - 5      -- 0   (truncated subtraction on Nat)
#eval (3 : Int) - 5      -- -2  (`(e : T)` is a type ascription)

-- ---- Defining functions ----------------------------------------------
-- Haskell:   double :: Int -> Int
--            double x = x * 2
-- Lean puts the arguments before the colon, with their types:
def double (x : Nat) : Nat := x * 2

#eval double 21          -- 42  (application is juxtaposition, as in Haskell)

-- Several arguments:
def add (x y : Nat) : Nat := x + y
#check add               -- add (x y : Nat) : Nat
#check @add              -- @add : Nat → Nat → Nat   (the curried type)

-- ---- Currying and partial application — exactly as in Haskell -------
def addFive : Nat → Nat := add 5
#eval addFive 10         -- 15

-- `→` is the function arrow (type `\to` in VS Code; `->` also works).

-- ---- Lambdas ---------------------------------------------------------
-- Haskell:  \x -> x + 1        Lean:  fun x => x + 1
#eval (fun x => x + 1) 4                 -- 5
#eval List.map (fun x => x * x) [1, 2, 3]  -- [1, 4, 9]
-- Shorthand: `·` is a hole. (· + 1) means fun x => x + 1.
#eval List.map (· * 10) [1, 2, 3]        -- [10, 20, 30]

-- ---- Local definitions -----------------------------------------------
-- `let` works like Haskell's let, no `in` needed on separate lines.
def cylinderVolume (r h : Float) : Float :=
  let base := 3.14159 * r * r
  base * h

#eval cylinderVolume 1.0 2.0

-- ---- if / then / else ------------------------------------------------
def absolute (n : Int) : Int := if n < 0 then -n else n
#eval absolute (-7)

-- ---- Polymorphism ----------------------------------------------------
-- Haskell:  identity :: a -> a
-- Lean makes the type variable an explicit (but implicit-ly filled)
-- argument written in curly braces: {α : Type}.
def identity {α : Type} (x : α) : α := x
#eval identity "same"
#check @identity         -- @identity : {α : Type} → α → α

-- `{...}` = implicit: Lean figures it out from the other arguments.
-- `(...)` = explicit: you pass it yourself.

-- EXERCISE 1: Define `square (n : Nat) : Nat`.
def square (n : Nat) : Nat := sorry

-- EXERCISE 2: Define `maxOf3 (a b c : Nat) : Nat` using if/then/else
--             (same as your Haskell lesson 04 exercise).
def maxOf3 (a b c : Nat) : Nat := sorry

-- EXERCISE 3: Define `compose {α β γ : Type} (g : β → γ) (f : α → β) : α → γ`.
--             (Lean already has this as `∘`, written `\comp`.)
def compose {α β γ : Type} (g : β → γ) (f : α → β) : α → γ := sorry

-- `sorry` is Lean's `undefined`: it fills any hole and gives a warning.
-- Replace each `sorry` and check your answers with #eval.

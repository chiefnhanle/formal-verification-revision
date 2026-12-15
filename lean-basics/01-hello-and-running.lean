-- =====================================================================
-- 01 · Hello Lean: running code, #eval, #check
-- =====================================================================
-- Lean 4 is two things at once:
--   1. a pure functional PROGRAMMING language (very like Haskell), and
--   2. a PROOF ASSISTANT: you state theorems and Lean checks your proofs.
-- We start with (1) because you already know Haskell, then move to (2).
--
-- Comments: `--` for one line (same as Haskell), `/- ... -/` for blocks.

/- This is a
   block comment. -/

-- ---- Commands that start with `#` talk to you, the reader -----------
-- In VS Code (with the "lean4" extension) hover over or put your
-- cursor on these lines and the result appears in the Infoview panel.
-- From the terminal, `lean 01-hello-and-running.lean` prints them.

#eval 1 + 2              -- 3        (like typing `1 + 2` in GHCi)
#eval "Hello, " ++ "Lean"  -- "Hello, Lean"
#check 1 + 2             -- 1 + 2 : Nat   (like `:t` in GHCi)
#check "hi"              -- "hi" : String

-- `#eval` = evaluate and print.   `#check` = show the type.
-- These are the two commands you will use constantly.

-- ---- main: a real executable ----------------------------------------
-- Same idea as Haskell's `main :: IO ()`.
def main : IO Unit :=
  IO.println "Hello, World from Lean!"

-- Run it from the terminal with:
--     lean --run 01-hello-and-running.lean

-- ---- Haskell → Lean cheat sheet (first look) -------------------------
--   Haskell                     Lean 4
--   x :: Int                    x : Int          (ONE colon for types)
--   x = 5                       def x : Int := 5 (`:=` defines)
--   ()                          ()  of type Unit
--   IO ()                       IO Unit
--   putStrLn                    IO.println
--   :t e                        #check e
--   ghci> e                     #eval e
--   `cons` is (:)               `cons` is (::)   (the colons swap!)

#eval 1 :: [2, 3]        -- [1, 2, 3]

-- EXERCISE 1: Change `main` to print your name.
-- EXERCISE 2: Use #check to find the types of `true`, `'a'`, `3.14`,
--             and `[1, 2, 3]`. Which ones surprise you?
-- EXERCISE 3: What does `#eval 7 - 10` print? Why? (Hint: #check 7.)

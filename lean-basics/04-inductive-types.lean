-- =====================================================================
-- 04 · Your own types: inductive and structure
-- =====================================================================
namespace Lesson04

-- ---- `inductive` = Haskell's `data` ----------------------------------
-- Haskell:  data Color = Red | Green | Blue
inductive Color where
  | red
  | green
  | blue
  deriving Repr          -- like `deriving Show`, so #eval can print it

open Color               -- so we can write `red` instead of `Color.red`

def Color.next : Color → Color
  | red   => green
  | green => blue
  | blue  => red

#eval red.next           -- Lesson04.Color.green   (dot notation!)

-- Constructors can carry data.
-- Haskell:  data Shape = Circle Float | Rect Float Float
inductive Shape where
  | circle (r : Float)
  | rect (w h : Float)
  deriving Repr

def Shape.area : Shape → Float
  | .circle r => 3.14159 * r * r      -- `.circle` = Shape.circle
  | .rect w h => w * h

#eval (Shape.rect 3 4).area           -- 12.0

-- ---- Recursive types -------------------------------------------------
-- This is how Nat and List are defined in Lean's core library:
--
--   inductive Nat where
--     | zero : Nat
--     | succ (n : Nat) : Nat
--
--   inductive List (α : Type) where
--     | nil  : List α
--     | cons (head : α) (tail : List α) : List α
--
-- `0` is notation for Nat.zero, `n + 1` for Nat.succ n,
-- `[]` for List.nil, `x :: xs` for List.cons x xs.

-- A binary tree:
inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
  deriving Repr

def Tree.size {α : Type} : Tree α → Nat
  | .leaf       => 0
  | .node l _ r => l.size + 1 + r.size

def Tree.toList {α : Type} : Tree α → List α
  | .leaf       => []
  | .node l v r => l.toList ++ [v] ++ r.toList

def sample : Tree Nat := .node (.node .leaf 1 .leaf) 2 (.node .leaf 3 .leaf)
#eval sample.size        -- 3
#eval sample.toList      -- [1, 2, 3]

-- ---- `structure` = Haskell record ------------------------------------
structure Point where
  x : Float
  y : Float
  deriving Repr

def origin : Point := { x := 0, y := 0 }
def p : Point := ⟨3, 4⟩                -- anonymous constructor ⟨ ⟩ (\< \>)

def Point.dist (a b : Point) : Float :=
  Float.sqrt ((a.x - b.x)^2 + (a.y - b.y)^2)

#eval origin.dist p      -- 5.0
#eval { p with x := 10 } -- record update, like Haskell's p { x = 10 }

-- ---- Option = Haskell's Maybe ----------------------------------------
--   Maybe a   →  Option α
--   Nothing   →  none
--   Just x    →  some x
def safeHead {α : Type} : List α → Option α
  | []     => none
  | x :: _ => some x

#eval safeHead [5, 6]              -- some 5
#eval safeHead ([] : List Nat)     -- none

-- (Haskell's Either a b is `Except ε α` or `Sum α β` in Lean.)

-- EXERCISE 1: Add a `triangle (b h : Float)` constructor to Shape and
--             extend `area`. Notice Lean errors until you handle it.
-- EXERCISE 2: Write `Tree.insert` for a binary search tree of Nat.
def Tree.insert (t : Tree Nat) (n : Nat) : Tree Nat := sorry
-- EXERCISE 3: Write `Tree.mirror` that swaps every left/right subtree.
def Tree.mirror {α : Type} : Tree α → Tree α := sorry

end Lesson04

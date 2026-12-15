# Lean 4 Basics: from Haskell to machine-checked design codes

Same format as `haskell-basics/`: work through the files in order. Each file
compiles. Read the comments, step through it in VS Code, then do the exercises.
Exercises are marked `EXERCISE` and hold a `sorry` (Lean's `undefined`).
Replace it until the file compiles with no `sorry` warnings.

## Setup

- VS Code + the **lean4** extension. Open this folder. The Infoview panel
  (right side) shows the goal at your cursor. Watching it is how you learn.
- `lean-toolchain` pins Lean v4.35.0, the same version as `~/thesis/proofs`.
- Terminal: `lean 06-tactics.lean` checks a file; `lean --run 01-hello-and-running.lean` runs `main`.
- Unicode: type `\to` →, `\forall` ∀, `\exists` ∃, `\and` ∧, `\or` ∨, `\not` ¬,
  `\iff` ↔, `\<` `\>` ⟨⟩, `\R` ℝ, `\l` ←, `\.` ·

## Phase 1: core Lean (no Mathlib, ever)

| #  | File                              | Topic | Haskell link |
|----|-----------------------------------|-------|--------------|
| 01 | `01-hello-and-running.lean`       | `#eval`, `#check`, `main` | 01 |
| 02 | `02-values-and-functions.lean`    | `def`, types, currying, `fun`, implicit `{α}` | 02, 03 |
| 03 | `03-patterns-and-recursion.lean`  | pattern matching, recursion, **termination** | 06, 07 |
| 04 | `04-inductive-types.lean`         | `inductive`, `structure`, `Option` | 10 |
| 05 | `05-propositions-and-proofs.lean` | Prop, `theorem`, `rfl`, Curry–Howard | 12 |
| 06 | `06-tactics.lean`                 | `intro exact apply rw unfold simp omega have` | |
| 07 | `07-logic.lean`                   | ∧ ∨ ¬ ↔ ∀ ∃: build and use | |
| 08 | `08-induction.lean`               | your lesson-12 paper proofs, now machine-checked | 12 |
| 09 | `09-verified-programs.lean`       | spec + proof for `inRange`, `maxOf3`, sorting | 04 |
| 10 | `10-design-code-checker.lean`     | **clause → checker → soundness → kernel-checked design** | |
| 11 | `11-rationals-no-mathlib.lean`    | `Rat`, `grind`, thesis rewrite R1 proved without Mathlib | |

Lesson 10 is the thesis pattern in miniature. If you can do its exercises from
scratch, you understand the architecture of `~/thesis/proofs/AS4100/Checker`.

## Phase 2: the thesis toolkit in core Lean only

No Mathlib means no download, fast builds, and you write everything yourself.

**What core Lean gives you:** `Rat` (exact decimals), `Nat`/`Int`, `omega`,
`grind` (which does linear arithmetic over `Rat`), `decide`, `simp`, `structure`,
`class`, `IO`, `Lean.Json`, `lake`.
**What it doesn't have:** `ℝ`, `sqrt`, `log`, `exp`, `Convex`, `Finset`, and the
tactics `linarith`, `nlinarith`, `field_simp` and `positivity`.

| Step | Concept | Core-Lean approach | Thesis analogue |
|------|---------|--------------------|-----------------|
| A | Inequalities on `Rat` | `grind` for linear goals; nonlinear goals = core `Rat.mul_*` lemma + `grind` | R1/R2 rewrites (lesson 11) |
| B | Finding lemmas | `#check @Rat.`, autocomplete, read names as `op_rel_op_of_hyp` | everywhere |
| C | Domain predicates | `Dom` Props: `0 < φ`, `C ≠ 0`. `Rat` also has `x / 0 = 0` | `CurveDom`, QUIRK theorems |
| D | Monotonicity | define `Monotone` yourself: `∀ a b, a ≤ b → f a ≤ f b` | "more load never helps" (lesson 10) |
| E | Piecewise clauses | `if` + `split`, `max`/`min`; continuity = values agree at the breakpoint | `ramp`, `cappedFactor`, regimes |
| F | Sums of terms | `List Rat` + `foldr`, proofs by list induction (lesson 08) | posynomials |
| G | Roots without `sqrt` | write clauses root-free: `D ≤ √A` ⇔ `0 ≤ D ∧ D*D ≤ A` | R3 (α_s), R4 (Perry–Robertson) |
| H | Templates | `structure`/`class`: a clause shape proved once, instantiated per clause | `ClausePatterns` |
| I | Checker soundness | `Decidable` instance → `decide` → `of_decide_eq_true` | `Checker/SoundClauses.lean` |
| J | Talking to Claude/solvers | `lake exe checker` reading JSON, `#print axioms` to confirm no `sorry` | `Checker/Dispatch.lean`, axiom audit |

**What you give up:** the parts of the CDE library that are about real
analysis, namely log-log convexity (T0), interval exactness (T1), AM–GM
condensation and continuity in the topological sense. Those need ℝ and are
Mathlib's territory. The AS 4100 checker side (the solver-verifier proposal)
fits core Lean well, because a checker has to compute, and ℝ doesn't compute
anyway. Specs over `Rat`, written root-free, are *exactly* what a checker can
decide.

**Resources:** *Theorem Proving in Lean 4* and *Functional Programming in
Lean* (both free, both use core Lean only). *Mathematics in Lean* assumes
Mathlib, so skip it unless you switch later.

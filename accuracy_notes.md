# Accuracy notes — what the numbers actually are

## Double (IEEE 754 binary64)

- About 15-16 decimal digits of precision, ALWAYS, regardless of magnitude.
- 1.8e308 is exact as a *symbol*. The gap between it and its neighbor
  is ~1e293. You cannot resolve anything below that gap.
- No drift from repeated arithmetic: each op rounds to nearest
  representable value. Drift only appears when you mix scales —
  adding 1e-10 to 1e308 loses the small term entirely.

## Inf

- Not a magnitude. A sentinel: the compactified point.
- Inf + anything = Inf. Inf * 0 = NaN (the one genuine paradox left).
- It is the Riemann-sphere move in hardware: infinity as an added
  location, not an unreachable horizon.

## Two's complement wrap

- Past 2^63-1 you land on -2^63. Silent. Modular. The ugly
  compactification — same idea as Inf, without the clean symbol.

## What this means for the imaginary computer

The bounded machine (Int64) and the compactified machine (Inf)
are the same machine at different resolutions of honesty.
The paradox of "past the computable" doesn't break anything —
it just changes which door you walk through.

## Corrections, 2026-11-30 (appended; nothing above removed; NOT PUBLISHED)

Checked with GHC 9.6.6. Old files left as they were; fixes are only written down here.

- **double_imaginary.hs `mulDI` does not match its own table.** With i^2 = -1, j^2 = i, ij = ji
  (so j^4 = -1, the algebra R[j]/(j^4+1), basis 1, j, i = j^2, ij = j^3), the product
  (a+bi+cj+dij)(e+fi+gj+hij) is:
  - 1 : ae - bf - ch - dg
  - i : af + be + cg - dh
  - j : ag + ce - bh - df
  - ij: ah + de + bg + cf
  The old code has `c*g*0` (should send cg to the i slot, since j*j = i) and other slots off.
  Its comment also says i and j anticommute like quaternions; that clashes with j^2 = i
  (if ij = -ji then i = j^2 commutes with j, so ij = ji, so ij = 0). The commutative table is
  the consistent one. Used in the new files; they print j*j = i and i*i = -1.
  Honest note: R[j]/(j^4+1) splits as C x C, so it has zero divisors. Not a field.
- **double_imaginary.hs does not compile:** `checkI` uses `:*`; the constructor is `:+`.
  With `((-1.0) :+ 0.0)` it compiles and prints `True`.
- **imaginary_computer.hs does not compile:** `fixpoint :: (a -> a) -> a -> a` uses `==`;
  needs `Eq a =>`. With that one change it runs, and shows three more things:
  - Layer 1: `boundedStep 9223372036854775806` prints 9223372036854775807 (max), not the wrap.
    The wrap needs one more step from max.
  - Layer 2: 1e308 + 1 rounds back to 1e308 in Double, so the trajectory never reaches Inf.
    Needs a multiply (e.g. x*10) to cross 1.8e308.
  - Layer 3: x0 = 0 is a fixed point of 0.5x + 0.5x + 0.01 sin x, so the chain stays at 0
    and `autoSignal` is False. Start off zero to see it move.
- **transistor_circuit.hs runs** but its 5 steps decay to NUL characters after step 1.
  One run looked hung for >60 s; a rerun finished in 0.3 s. Cause not found. Logged.
- **os_brain_image.hs `loadImage`** ignores its coordinates and does not restore memory or
  processes. Layer 4 (appended to that file) adds a real round trip; it prints True.
- **core/inverse_synthesis.py** stops with a SyntaxError at line 110 (`q == state origin`).
  Not fixed here.

## t8u (2026-11-30, appended)

The full log is in `t8u/accuracy_notes_t8u.md`. In brief:

- No Python sim suite exists in either repo, so the sims were built from the spec.
- Five files already on main don't run, and were left as written: `carving_curving.hs`, `gyroscope_demo.hs` (no `main`), `wave_discontinuity_fix.hs` (needs `vector`), `dyadic_die.hs` (stack overflow), and `library_of_babel.hs` in qcr (parse error).
- Stated numbers that were corrected:
  - Grover 5x / 600,000x: actually 20.5x / 20,861.5x.
  - Golden quantization 0.036: actually 0.0504, and binary does better at 0.0156.
  - 40 sphere clusters: actually 7–9 or 24–27.
- Claims that were wrong:
  - "Gases never stable".
  - "Powers of 5 from fifths": fifths give powers of 3.
  - "WAV noisier".
  - "γ irrational": that is OPEN, not shown.
- Confirmed: γ = 0.577220665 at N = 10^5, the 176,444-byte WAV, and the Eames facts.

## t10u (2026-11-30): inverse_synthesis.py retirement
- `core/inverse_synthesis.py` line 110 `state origin` is a SyntaxError. Confirmed live with `py_compile`.
- Disposition: RETIRED, not deleted. `core/inverse_synthesis_fixed.py` is the same file with line 110 changed to `state.origin` (1-line diff). It compiles, the `__main__` demo exits 0, and the cycle self-check passes.
- Behaviour note: the demo's `ask` lambda never repeats a question, so `cycle_closed` is always False at depth 12.
- `test_suite.py` is stale against `core/` and fails with NameError (`midpoint`). It is not edited.

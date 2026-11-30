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

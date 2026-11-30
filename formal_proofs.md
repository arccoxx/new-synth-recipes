# Formal Proof Scaffolding

Targets for Agda or Coq. Each claim maps to a theorem shape.

## 1. Dyadic density

Theorem: for all rationals x < y there exists n and m, m' such that
x < m/2^n < m'/2^n < y. (Cantor's original midpoint argument.)
Proof sketch: choose n with 1/2^n < y-x; pick m = ceil(x*2^n).

## 2. Midpoint closure

Theorem: the midpoint of two dyadics at depth n is a dyadic at depth n+1.
Trivial from the definition — but it means the bilinear intermerge never
leaves the lattice. The curve stays on the grid.

## 3. Entropy scaling

Theorem: Shannon entropy of a uniform distribution over L^n outcomes is
n * log2(L). Direct from definition. This is the n-way qudit signature.

## 4. Fifth resolution

Theorem: the circle-of-fifths map f(x) = 3x mod 2 on the octave fails to
close at the 12th iteration (Pythagorean comma = (3/2)^12 / 2^7 = 531441/524288).
The just-intonation alternative (pure 3:2 at every step) is a group action
without fixed-point failure at finite depth — it just doesn't tile the
octave evenly. Two different locks: one periodic, one perfect.

## 5. Fixed-point existence for monotone maps

Theorem (Knaster-Tarski): a monotone map on a complete lattice has a
least fixed point. This is the Y-combinator's mathematical warrant —
the constructor that builds itself exists because the lattice is complete.

## 6. CFL stability

Theorem: the discrete wave update is stable iff dt <= dx/c. The grid
must respect the continuum's speed limit or the discrete step exits its
own light cone. Discreteness inherits the continuum's causality.

Each of these is a few lines in Agda. The repo's claims are not
metaphor — they're theorems with short proofs waiting to be written.

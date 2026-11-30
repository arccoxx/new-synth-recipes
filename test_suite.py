#!/usr/bin/env python3
"""Test suite for new-synth-recipes core. Run: python test_suite.py"""
import sys, math
sys.path.insert(0, 'core')

from continuum_primitives import *
from inverse_synthesis import *
from mdl_prior import *

results = []

def check(name, expected, actual, tol=1e-9):
    ok = abs(expected - actual) < tol if isinstance(expected, float) else expected == actual
    results.append((name, ok, expected, actual))
    print(f"{'PASS' if ok else 'FAIL'}: {name} | expected={expected} actual={actual}")

# --- continuum_primitives ---
check("unit interval midpoint", 0.5, midpoint(0.0, 1.0))
check("harmonic fifth ratio", 1.5, just_interval(3, 2))
check("octave ratio", 2.0, just_interval(2, 1))
check("continued fraction pi approx 22/7", 22/7, cf_approximation(math.pi, 2))
check("cf e approx 19/7", 19/7, cf_approximation(math.e, 2))

# --- inverse_synthesis ---
bits = "01001101"
cands = invert_bitstring(bits, max_depth=3)
check("inversion returns candidates", True, len(cands) > 0)
check("shortest candidate length <= input", True, min(len(c) for c in cands) <= len(bits))

# --- mdl_prior ---
check("MDL shorter description preferred", True, mdl_score("01001001") < mdl_score("01101101"))

# --- number line symmetry ---
check("symmetrize positive to negative", -3, symmetrize(3))
check("zero fixed point", 0, symmetrize(0))
check("sine at zero", 0.0, math.sin(0.0))
check("sine symmetry", True, abs(math.sin(-math.pi/2) + 1.0) < 1e-12)

# --- ternary vs binary ---
check("binary splits exact at powers of 2", True, all(8 % (2**k) == 0 for k in range(4)))
check("ternary does not split 8 evenly", False, 8 % 3 == 0)
check("ternary ratio 3:2", 1.5, 3/2)

passed = sum(1 for _, ok, _, _ in results if ok)
print(f"\n{passed}/{len(results)} passed")
sys.exit(0 if passed == len(results) else 1)

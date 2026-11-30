# Accuracy notes, t8u (append-only log; provisional, NOT PUBLISHED)

## Failures, retries and ambiguities, in the order they happened

1. **The Python suite was not found.** I searched both repos and the box for grover, mascheroni and golden in .py files and found nothing.
   `test_suite.py` in new-synth-recipes tests other functions.
   All seven simulations were implemented from the t8u spec, with their setups written out.
2. **Five files already on main don't run** (pushed 14:22 and 14:27 ET, before this stage; left untouched):
   - `carving_curving.hs` and `gyroscope_demo.hs`: no `main`.
   - `library_of_babel.hs` (qcr only): parse error at line 78.
   - `wave_discontinuity_fix.hs`: needs the `vector` package, which isn't installed.
   - `dyadic_die.hs`: prints "midpoint test: True", then hits a stack overflow in the fill test.
3. **Compile retries in my own files.**
   - SimSuite: an ambiguous `printf` return type. Fixed with an annotation.
   - DyadicDie: my first `isDyadic` was wrong and reported the d6 probabilities as dyadic. Fixed with a power-of-2 test, and the run now prints False.
   - LiterateMath: ambiguous numeric types. My first Fejer mean left out S_0 and gave 1.0201 > 1. Fixed to sigma_n = mean(S_0..S_n), which now gives 0.93.
4. **Gyroscope parameters.** With damping g = 0.05, the spin had not stabilised after 1000 steps (83.3 deg off the axis at the end).
   I added g = 0.5, which reaches 0.06 deg. Both runs are reported.
   The pen trace shows one dip that dies out, not many loops, and the caption says so.
5. **Sphere locking**, seed 20261130: the bounded-confidence run hit the 300-step cap without getting under 1e-12 rad of movement.
   The cluster count (9) was already fixed by then; the other seeds converged in 11 and 13 steps.
6. **Timings in Sim 4** come from runghc (interpreted) and change from run to run by about 5%.
   The numbers embedded in SimSuite.lhs are from the run saved in outputs/SimSuite.out.
7. **Ambiguous specs, and the reading I chose:**
   - Grover "speedup": the query ratio (N+1)/2 ÷ k.
   - "Locking": both bounded-confidence and leader clustering.
   - The JI ratios: played in sequence, 0.4 s each.
   - "Bilinear integration of dice": convolution.
   - "Holographic intermerging": a smoothstep blend over the before × after matrix.
8. **The brief's conjugacy formula needed a fix.** x = sin²(πθ/2) conjugates the TENT map to the logistic map.
   For the doubling map the semi-conjugacy is x = sin²(πθ), and it is 2-to-1. LiterateMath §9 checks this.

## Places where a stated number or claim was wrong

- **Grover:** 5x at 10 qubits is really 20.5x; 600,000x at 30 qubits is really 20,861.5x.
  The older README's "~500x at 10, ~650,000x at 30" is also wrong. 512 is just N/2 at n = 10.
  No standard convention gives 600,000: N/k = 41,723 and sqrt N = 32,768 at n = 30.
- **Grover:** "real arithmetic speedups on classical matrices" is FALSE. Simulating costs k·N, which is more than N/2.
- **Golden quantization:** the 0.036 was not reproduced (got 0.0504), and binary steps beat golden ones (0.0156).
  The older README's "0.37 to 0.036" couldn't be reproduced because no setup was given.
- **Sphere:** "40 clusters" came out as 7–9 (bounded confidence) or 24–27 (leader clustering).
- **γ:** the older README says the sum yields "an irrational". γ's irrationality is unproven (OPEN).
- **"Gases never stable":** FALSE (ideal-gas equilibrium is stable).
- **"Powers of 5 from fifths":** fifths give powers of 3. Powers of 5 come from thirds (5:4).
- **"WAV noisier / stacking error":** FALSE. The noise floor comes from bit depth (98.08 dB at 16-bit). Mixing M tracks adds 10·log10 M dB.
- **"QC is quadratic equations":** FALSE as stated. True parts: the Born rule is quadratic and Grover's speedup is quadratic.
- **Eames:** 10^24 m, 10^-16 m, 10 s out and 2 s in were all verified. Nuance: 2 s per power applies on the return to 1 m; the zoom below 1 m slows back down.
- **ArcGIS geodesics:** these are spherical (great circles), not hyperbolic.

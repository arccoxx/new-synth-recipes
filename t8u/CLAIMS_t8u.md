# t8u: biggest claims first, with verdicts (provisional, NOT PUBLISHED)

Every number below came from a `runghc` run on 2026-11-30. Outputs are
embedded at the bottom of each `.lhs` file and saved in `outputs/`.
Labels: **TRUE** (standard, checked), **FALSE** (contradicted by the run
or by theory), **OPEN** (not settled), **SPECULATIVE** (metaphor or
interpretation).

## Biggest claims

1. **Grover scaling.** Stated: 5x at 10 qubits, 600,000x at 30.
   Measured query ratio ((N+1)/2) / k: **20.5x at 10, 20,861.5x at 30**.
   It grows like (2/pi) sqrt N. **Stated numbers: FALSE.** The quadratic
   query speedup: **TRUE** (and optimal, BBBZ 1997).
   Simulating it classically costs k x N = 2.8e13 amplitude updates at
   n = 30, against 5.4e8 brute-force checks. So "real speedups on classical
   matrices" is **FALSE**: the simulation is slower than plain search.
2. **gamma from summation.** H_N - ln N = **0.577220665** at N = 100,000.
   The error is 5.000e-6, which equals 1/(2N), inside the proven bound. **TRUE.**
   Caveat: whether gamma is irrational is **OPEN** (unproven). Getting gamma
   from this sum is how gamma is *defined*, not a surprise.
3. **Residual quantization, golden-ratio steps, mean error 0.036.**
   Five stages with steps phi^-k give **0.0504**, not 0.036.
   0.0365 is only the ideal value (last step / 4).
   Binary steps 2^-k do better: **0.0156** with 5.00 bits, against 4.58 bits for golden.
   Shifting a bin centre to 0.618 makes things worse: **0.2640 vs 0.2500**.
   **0.036: not reproduced (FALSE under this setup; the Python setup is missing). "Golden beats binary": FALSE.**
4. **Qudit entropy n log2 L.** 2.0000, 3.1699, 6.9658 bits for (L,n) = (2,2), (3,2), (5,3). **TRUE**, but trivial:
   it is the maximum entropy of L^n equally likely outcomes. A non-uniform qutrit gives less (3.4703 < 4.7549).
5. **Before/after traversal, 1000 links over 50,000 events, no slowdown.**
   With array links: **686 ns per traversal at 1000 links, 670 at 10, 938 at 10,000**. Round trips are exact.
   A list lookup costs 6205 ns. **TRUE** (O(1) array reads; the timings depend on the machine).
6. **Sphere locking, 300 particles to 40 clusters below 30 deg.**
   Bounded-confidence locking gives **7 to 9 clusters**; one-pass leader clustering gives **24 to 27** (3 seeds).
   **40: FALSE** under both readings (the original setup is missing).
7. **Just-intonation WAV, 176 KB, 2 s.** 88,200 samples, 176,400 data bytes, **176,444 bytes** in total
   (176.4 kB decimal, 172.3 KiB). **TRUE.** Notes: 220, 330, 366.67, 385, 440 Hz.
   7:4 is 31.17 cents flat of 12-TET.
8. **Dyadic die.** Convolving the dyadic coins D_1 ... D_8 gives exactly 256 outcomes m/256, each with probability 1/256.
   Convolution is bilinear (checked exactly). **TRUE.** Two d6 give 1/36 ... 1/6, which is not dyadic.
9. **Before/after discontinuity fix.** The raw splice jumps by 0.578. After intermerging (smoothstep blend
   over the before x after matrix), the largest step is 0.000628 and the slope jump falls from 5789 to 0.020 (C1).
   **TRUE** as a crossfade or partition of unity. Calling it "holographic" is **SPECULATIVE**.
10. **Gyroscope self-stabilisation, 1000 iterations.** Torque-free spin: axes 1 and 3 are stable
    (1.15 and 0.81 deg of wander); axis 2 tumbles (89.9 deg).
    With internal damping (g = 0.5), the spin goes from 87.14 to **0.06 deg** off the max-inertia axis,
    and energy settles at its floor of 0.17208. **TRUE** (major-axis rule).
    Coupled rotors lock at 30.00 deg (predicted 30.00).
11. **Wave fix: continuous non-integer quantization.** Soft map S(x) = x - (d/2pi) sin(2pi x/d) with d = 1/phi
    (1.618 cells). Largest jump: 0.00200 against 0.618 for hard rounding. Units are attracting and cell centres
    repelling. The Banach bound is checked. **TRUE.**
12. **Twice-generative lookup.** A table of (H_n, gamma_n) is built once. A lookup is O(1) and matches the
    100,000-term recomputation to 1e-12. **TRUE** (memoisation).
13. **CFL.** C = 0.5, 0.9 and 1.0 are stable (C = 1 is an exact shift). C = 1.05 grows to 1.478 and
    C = 1.5 reaches 3.0e43. **TRUE.**

## What they refute (and what they do not)

- Refuted, for real: "quantization must sit on integer bins". Non-integer steps and soft (continuous)
  quantizers are standard and work (items 3, 11). But golden-ratio steps are not better than binary.
- Refuted, for real: "a jump at a split is unavoidable". A blend over the before x after matrix makes it C1
  (item 9), and Fejer averaging removes the Gibbs overshoot (LiterateMath section 13).
- NOT refuted: "quantum advantage needs quantum hardware". The classical simulation costs more than
  classical search (item 1).
- NOT refuted: "CS impossibilities are real". Nothing here touches any impossibility theorem.

## Implications (what we can do now)

- Use Grover's sqrt N as the honest benchmark. Any speedup claim has to beat (2/pi) sqrt N queries on real hardware.
- Use soft quantizers and C1 blends wherever a pipeline has a split (audio edits, sensor hand-offs, stroke chaining).
- The γ, CFL and Banach checks are reusable test oracles for later files.

## Stacking theory on the Powers of Ten ladder (concise, SPECULATIVE mapping)

| Layer (Aidan) | Real structure it rides on | Powers of Ten rung (Eames 1977) |
|---|---|---|
| Dyadic (base-2 splits) | binary expansion, 2t mod 1 | 10^-16 m quarks: the smallest split shown |
| Fifth (3:2) | powers of 3, Pythagorean comma 23.46 c | 10^-14 to 10^-10 m: nucleus to atom |
| Just temperament (5-limit) | major triad 4:5:6, syntonic comma 21.51 c | 10^-9 to 10^-5 m: molecules to cells |
| Tempo (time locking) | phase locking, Adler / Kuramoto | 10^-4 to 10^0 m: tissue to the picnic, 1 m |
| Resolution (before/after merge) | C1 blend, Fejer mean | 10^1 to 10^4 m: park to city |
| Mode (standing pattern) | normal modes, eigenvectors | 10^7 m: Earth |
| Super-mode | modes of coupled systems | 10^9 to 10^13 m: solar system |
| Continuum | limits, completeness (Banach) | 10^16 to 10^21 m: stars to galaxy |
| Intelligence | none established | 10^24 m: the film's outer edge |

One decade is log2 10 = 3.32 octaves. That is the one exact bridge between the ladder and the tuning layers.

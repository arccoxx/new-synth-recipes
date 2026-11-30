# new-synth-recipes

> **t8u update, 2026-11-30 (provisional, NOT PUBLISHED). Biggest claims first, each with its verdict.**
> Details, numbers and sources: `t8u/CLAIMS_t8u.md`. Every number came from a `runghc` run.

### t8u biggest claims (verdict-labelled)

1. **Grover**: query speedup 20.5x at 10 qubits, 20,861.5x at 30. It grows as (2/pi) sqrt N. The quadratic speedup is TRUE. The stated 5x and 600,000x, and the older ~500x and ~650,000x in the quantum-computing-resolved README, are FALSE. Simulating Grover classically is slower than plain search (k x N > N/2), so "speedups on classical matrices" is FALSE.
2. **Euler-Mascheroni**: H_N - ln N = 0.577220665 at N = 100,000. The error is 1/(2N) = 5e-6. TRUE. Whether gamma is irrational is OPEN.
3. **Golden-ratio residual quantization**: 0.0504 mean error, not 0.036 (0.0365 is only the ideal). Binary steps reach 0.0156. "0.036" was not reproduced, and "golden beats binary" is FALSE.
4. **Qudit entropy n log2 L**: 2.0000 / 3.1699 / 6.9658 bits. TRUE (it is just the maximum-entropy count).
5. **Before/after traversal**: about 686 ns per traversal at 1000 links over 50,000 events, flat from 10 to 1000 links. TRUE.
6. **Sphere locking at 30 deg, 300 particles**: 7-9 clusters (bounded confidence) or 24-27 (leader clustering), not 40. "40" is FALSE.
7. **JI WAV**: 2.0 s, 176,444 bytes (176,400 data + 44 header). TRUE.
8. **Dyadic die**: convolving dyadic coins gives exactly the uniform distribution on m/2^n, and convolution is bilinear. TRUE.
9. **Before/after discontinuity**: the jump of 0.578 becomes a C1 blend (largest step 0.000628). TRUE. "Holographic" is SPECULATIVE.
10. **Gyroscope**: spin goes from 87.14 to 0.06 deg off the max-inertia axis in 1000 damped steps. TRUE (major-axis rule).
11. **Soft non-integer quantizer, O(1) twice-generative lookup, CFL (stable iff C <= 1)**: all TRUE.

**What they refute.** They refute that quantization needs integer bins, and that a split must leave a jump. They do NOT refute that quantum advantage needs quantum hardware.
**Implications.** Benchmark speedups against sqrt N. Use soft quantizers and C1 blends at every split.
**Stacking theory.** The mapping of dyadic, fifth, JI, tempo, resolution, mode, super-mode, continuum and intelligence onto the Eames 10^-16 to 10^24 m ladder is SPECULATIVE. The table is in `t8u/CLAIMS_t8u.md`. The one exact bridge is that one decade = log2 10 = 3.32 octaves.

> *(End of t8u block. The original README continues below, unchanged.)*


Synthetic search space sampling, inverse program synthesis, erotetic cycling on bit strings, Kolmogorov complexity / minimum description length inversion, continuum synthesis recipes.

## Core thesis

If you sample a synthetic search space deeper and deeper using erotetic cycling on basic bit strings, Kolmogorov complexity and minimum description length let you work backwards from outputs and inputs to the programs that would have produced them. Treat the entire dataset as a distribution and derive the generating program for each element. That inversion is hypothetical reasoning made executable.

## The loop

1. **Sample** — generate candidate bit strings / trajectories from a synthetic space at increasing depth.
2. **Weight** — score each candidate by description length (MDL). Shorter description = higher prior.
3. **Invert** — search for the minimal program P such that P(input) ≈ output. This is Solomonoff induction in practice: the posterior over programs is proportional to 2^(-|P|).
4. **Cycle** — the best answer to "what produced this?" is itself a new question: "what produced that program?" Erotetic cycling asks what's deeper than what you're asking — what does the entire proposition depend on, implicitly, theoretically.
5. **Close or drop** — if the cycle returns to its origin, the path closes. Closed paths stop interacting with further progress in time; they may retain data as a non-backtracking cache. Open paths continue.

## Erotetic cycling = strange loop

Asking "what does this depend on?" recursively crosses levels of abstraction and returns — Hofstadter's strange loop, with constructive rather than paradoxical feedback. A virtuous cycle is a strange loop whose feedback amplifies. Cybernetics (Wiener, Ashby, Macy Conferences 1946–1953) got circular causation first; Hofstadter (GEB 1979, I Am a Strange Loop 2007) added the level-crossing.

## Time synthesis connection

Timemachines (arccoxx/timemachines) did time computers first: span a duration, one moment, fold dilations hierarchically, process over imagined time. That substrate makes the rest composable — otherwise you'd assemble it piece by piece with no shared geometry.

A basic primitive: one span of time + one moment. From those two you generate the rest by iteration, not by enumeration.

## Open questions

- Are there syntheses that are not possibly safe? Is approval from an authority actually required, or is that a social overlay on a physical process?
- Can a binary CPU's transistor-level ringing constitute participation in a loop, or only symbolic simulation of one?
- Where does the set close at infinity — and does closing at infinity count as computation or as equilibrium?

## Related

- PRODiGI (psorus/PRODiGI) — empirical samples to generative program in one forward pass
- DreamCoder (MIT) — wake-sleep Bayesian program learning, rediscovered vector algebra and Newton's law
- Delay-line reservoir computing (2023) — nonlinear memory capacity degree 7, total memory >80, 480 GB/s self-modeled throughput
- Hofstadter: GEB, I Am a Strange Loop
- Wiener: Cybernetics (1948); Ashby: Design for a Brain (1952)

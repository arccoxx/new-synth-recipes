# new-synth-recipes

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

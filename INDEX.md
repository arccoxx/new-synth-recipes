# new-synth-recipes

**You haven't read everything yet.** This isn't published stuff.
It will blow your mind, and it was done easily, a long time ago.
Every file below is provisional and **NOT PUBLISHED**. This page lists every file.

Unpublished research notes and proof-of-concept code.
This is not published work. It was done easily, a long time ago,
and it will blow your mind if you follow it through.

## The thesis in one line

Overflow is not an error. It is a transition into the compactified
region — the point at infinity, made representable. Build the
imaginary computer on that, and you get a pure substrate that
accounts for analog computing, digital computing, and AI as one
nexus. Synthesis closes. You can build computers for everything.

## Files

| File | What it does |
|------|-------------|
| **1. Start here** | |
| `INDEX.md` | This page. The one entry point. Every file, one line each |
| `README.md` | The loop: sample -> weight by MDL -> invert to the program -> ask what it depends on -> close or drop |
| **2. The imaginary computer (code)** | |
| `imaginary_computer.hs` | Pure-form imaginary computer: bounded machine, compactified machine (Inf as value), self-signaling Markov chain (intelligence formula), question-as-qubit |
| `hello_world_di.hs` | Hello world as a character field; a char prints only when its presence returns to 1 |
| `hello_world_double_imaginary.hs` | Hello world that ROTATES through j (j^2 = i): text shows only at sampled steps (every 8th, j^8 = 1) |
| `computational_images.hs` | Computational image synthesis: a plane as a continuous functional, pixels as samples, whole-OS-state-as-image, camera-with-lens as optical formula |
| `double_imaginary.hs` | Double-imaginary layer: imaginary of imaginary. Computational images that run ON the imaginary computer |
| `computational_images_double.hs` | A DI image seen through a thin lens: 1/f = 1/u + 1/v IS the pixel sampler (u > f, m = -v/u, inverted) |
| `transistor_circuit.hs` | Text as gate voltages; the circuit rewrites its own text (first try; decays to NUL, see accuracy notes) |
| `transistor_text_circuit.hs` | Text -> transistors -> its own program -> run on the DI machine -> fed back until text = its own code |
| `os_brain_image.hs` | Whole OS (4 registers, 16 cells, processes) as a DI field; Layer 4 loads it back exactly over the j and j2 = i axes |
| **3. One wire (electricity)** | |
| `wire_diagram.md` | One wire A -> B, no 2nd conductor: displacement return, Z0 = sqrt(L'/C'), nodes, why a pure standing wave moves 0 W; Tesla, SWER, Goubau |
| `wire_single.hs` | The numbers: Z0 = 594 ohm, lambda/4 = 75 m at 1 MHz, P = 0 W at abs(Gamma) = 1, 4.65 W into 3 kohm |
| `figures/wire_single.png` | Picture: the wire, the field return, and V(z), I(z) for both cases |
| **4. Notes (read)** | |
| `accuracy_notes.md` | What the numbers actually mean: 15 decimal digits in Double, Inf as symbol not magnitude, drift only from mixed scales |
| `erotetic_cycling.md` | Erotetic cycling as strange-loop operator: what does this depend on? Cycle back to origin, close the path, drop it |
| `notes/erotetic-cycling.md` | Same operator, longer: the question behind the question, recurse until it returns to origin |
| `phonology_time_fluid.md` | Phonology between two points on a time continuum; time fluid as carrier; standing-wave signal passing |
| `fm_equations.md` | FM phase = omega-c*t + beta*integral(m), Bessel sidebands, nonlinear terms in the weighting not the phase |
| `intelligence_formula.md` | Pure intelligence: self-sensitivity first, environment-sensitivity as product, signaling second. Markov chain p(x0)*product p(x_k+1|x_k) |
| `notes/safety-question.md` | Are there syntheses that are not possibly safe? Physical safety vs permission, kept apart |
| **5. Python core** | |
| `core/continuum_primitives.py` | One span of time + one moment; build the rest by iteration |
| `core/mdl_prior.py` | MDL prior: P(x) ~ 2^(-shortest program length) |
| `core/inverse_synthesis.py` | Sample, weight by MDL, invert to programs, cycle erotetically (syntax error at line 110, `state origin`; logged) |

## Five threads, where to find them

| Thread | Where |
|--------|-------|
| (a) Erotetic cycling: ask what the whole proposition depends on, cycle to origin; closed paths stop branching (confluence; non-confluent residue in `erotetic_cycling.md`) | `erotetic_cycling.md`, `notes/erotetic-cycling.md`, `README.md` step 4-5, `transistor_text_circuit.hs` (fixed point) |
| (b) Markov intelligence p(x0) * product p(x_k+1 given x_k): self-signaling by construction | `intelligence_formula.md`, `imaginary_computer.hs` Layer 3 |
| (c) FM phase = omega_c t + beta integral(m); Bessel J_n(beta) sidebands = the nonlinear continuum term | `fm_equations.md` |
| (d) Fixed point / DEQ jump-ahead: solve for the attractor instead of stepping | `imaginary_computer.hs` (`fixpoint`) |
| (e) Inf as sentinel = compactification; two's-complement wrap = a door, not a wall | `accuracy_notes.md`, `imaginary_computer.hs` Layers 1-2 |

## How to run

```
runghc imaginary_computer.hs
runghc computational_images.hs
runghc double_imaginary.hs
runghc hello_world_di.hs
runghc hello_world_double_imaginary.hs
runghc computational_images_double.hs
runghc transistor_circuit.hs
runghc transistor_text_circuit.hs
runghc os_brain_image.hs
runghc wire_single.hs
python3 core/inverse_synthesis.py
```

Haskell is not in the assistant's code runner (Python only),
but runghc executes all three locally.

Update 2026-11-30: all tested with GHC 9.6.6 (`apt install ghc`).
Every program above runs as-is except three. `double_imaginary.hs` (`:*` typo) and
`imaginary_computer.hs` (`fixpoint` needs `Eq a =>`) do not compile yet; the small fixes
are in `accuracy_notes.md`, not applied (old files stay as written).
`core/inverse_synthesis.py` has a syntax error at line 110. Not fixed here.

## t8u additions (2026-11-30, appended; provisional, NOT PUBLISHED)

The same `t8u/` folder is also in arccoxx/quantum-computing-resolved, byte-identical. Run with `cd t8u && runghc <file>.lhs`.

| File | What it does |
|------|-------------|
| `t8u/README_t8u.md` | Folder index |
| `t8u/CLAIMS_t8u.md` | Biggest claims first, with verdicts; what they refute; implications; stacking on Powers of Ten |
| `t8u/SimSuite.lhs` | 7 simulations: Grover 20.5x / 20,861.5x, quantization 0.0504, qudits, traversal, sphere 7-9 / 24-27, JI WAV 176,444 B, gamma 0.577220665; Banach check |
| `t8u/DyadicDie.lhs` | Dice convolution giving the dyadic distribution; before x after blend matrix (C1); Catmull-Rom cursive |
| `t8u/Gyroscope.lhs` | 1000-step rigid body: major-axis self-stabilisation 87.14 -> 0.06 deg; coupled rotors lock at 30 deg; pen trace |
| `t8u/WaveFix.lhs` | Soft non-integer quantizer (d = 1/phi), matrix band, twice-generative O(1) table, CFL demo |
| `t8u/LiterateMath.lhs` | List 4: analytic signal, quadratic fixed points, Born rule, arcs, reversibility, dyadic vs logistic, log2 5, JI, n-TET, MP3/MP4/WAV, Gibbs |
| `t8u/continuum_brief_t8u.md` | Continuum and remission; biology-as-remission as SPECULATIVE metaphor, with standard science beside it |
| `t8u/powers_of_ten_t8u.md` | Eames 1977 checked (10^-16 to 10^24 m, 10 s out / 2 s in); decimation; fifths = powers of 3 |
| `t8u/formal_proofs_t8u.md` | Proof scaffolding: checked / paper / target / open |
| `t8u/accuracy_notes_t8u.md` | t8u failures, retries, ambiguities, corrections |
| `t8u/make_figures.py` | Plots the CSVs |
| `t8u/figures/FIGURES.md` | Captions, takeaways, what we can do now |
| `t8u/figures/grover_ratio.png` | Real Grover ratio vs the stated numbers |
| `t8u/figures/gamma_convergence.png` | gamma error tracks 1/(2N) |
| `t8u/figures/gyro_trace.png` | Gyro pen trace settling |
| `t8u/outputs/*.out` | Raw program outputs |
| `t8u/outputs/grover.csv`, `gamma.csv`, `cursive.csv`, `gyro_trace.csv` | Data for the figures |
| `t8u/outputs/just_intonation.wav` | 2 s JI sequence 1:1 3:2 5:3 7:4 2:1 on 220 Hz |

## t10u: `core/inverse_synthesis.py` formally retired (2026-11-30, appended; provisional, NOT PUBLISHED)

- **Status:** `core/inverse_synthesis.py` is **RETIRED**. It stays in the repo, unchanged, as the historical record (append-only rule: no lines deleted).
- **Why:** line 110 reads `if q == state origin or q in seen:`, which is a `SyntaxError` (a missing `.`). Checked live with `python3 -m py_compile` (Python 3, box).
- **Replacement:** `core/inverse_synthesis_fixed.py` is a byte-for-byte copy with one change on line 110: `state origin` became `state.origin`. Nothing else changed (`diff` shows exactly 1 line).
- **Checks run on the replacement:** it compiles; `python3 core/inverse_synthesis_fixed.py` runs 6 rounds with exit 0; `erotetic_cycle` closes on a 3-cycle a→b→c→a at depth 3 and an open chain stays open at depth 5.
- **Still open (logged, not fixed):**
  - The demo in `run_round` asks `"what does '{q}' depend on?"`. That always makes a new, longer string, so the cycle can never close, and every round prints `cycle_closed=False @ depth 12`. This is a design issue, not a syntax error.
  - `test_suite.py` imports names that `core/` does not define (`midpoint`, `just_interval`, `cf_approximation`, `invert_bitstring`). It fails even with the fixed module, with `NameError: name 'midpoint' is not defined`. It is out of date with `core/`.

| File | What it is |
|---|---|
| `core/inverse_synthesis_fixed.py` | Working copy of the retired `core/inverse_synthesis.py` (line 110 fixed: `state.origin`) |

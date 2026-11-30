# new-synth-recipes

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
| `imaginary_computer.hs` | Pure-form imaginary computer: bounded machine, compactified machine (Inf as value), self-signaling Markov chain (intelligence formula), question-as-qubit |
| `computational_images.hs` | Computational image synthesis: a plane as a continuous functional, pixels as samples, whole-OS-state-as-image, camera-with-lens as optical formula |
| `double_imaginary.hs` | Double-imaginary layer: imaginary of imaginary. Computational images that run ON the imaginary computer |
| `accuracy_notes.md` | What the numbers actually mean: 15 decimal digits in Double, Inf as symbol not magnitude, drift only from mixed scales |
| `erotetic_cycling.md` | Erotetic cycling as strange-loop operator: what does this depend on? Cycle back to origin, close the path, drop it |
| `phonology_time_fluid.md` | Phonology between two points on a time continuum; time fluid as carrier; standing-wave signal passing |
| `fm_equations.md` | FM phase = omega-c*t + beta*integral(m), Bessel sidebands, nonlinear terms in the weighting not the phase |
| `intelligence_formula.md` | Pure intelligence: self-sensitivity first, environment-sensitivity as product, signaling second. Markov chain p(x0)*product p(x_k+1|x_k) |

## How to run

```
runghc imaginary_computer.hs
runghc computational_images.hs
runghc double_imaginary.hs
```

Haskell is not in the assistant's code runner (Python only),
but runghc executes all three locally.

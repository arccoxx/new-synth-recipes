-- one_step_inverse.hs
-- Synthesize 5 minutes of 100 interacting people as ONE inverse process.
-- No real-time iteration. The continuum is processed directly.
-- The end state is the fixed point; the trajectory is implied, not computed.

module OneStepInverse where

import Data.Complex

-- A person is a harmonic oscillator: frequency = identity, phase = state.
type Person = (Rational, Double)  -- (frequency ratio, phase)

-- 100 people = 100 oscillators. The ensemble is a superposition.
type Ensemble = [Person]

-- Interaction: two people couple when their frequency ratio is rational.
-- Irrational pairs don't lock — they beat. The beat IS the interaction.
couples :: Person -> Person -> Bool
couples (f1, _) (f2, _) = denominator (f1 - f2) > 0

-- The entangled state: all 100 people as one field.
-- Not 100 simulations. One field whose modes are the people.
entangledField :: Ensemble -> (Double -> Complex Double)
entangledField people t = sum
  [ mkPolar 1 (2 * pi * fromRational f * t + ph)
  | (f, ph) <- people ]

-- The inverse: given the final field, recover the ensemble.
-- This is the DEQ jump. You don't run 5 minutes. You solve for it.
-- In practice: FFT the field, read the frequency peaks, each peak = one person.
inverse :: (Double -> Complex Double) -> [Double] -> Ensemble
inverse field sampleTimes = undefined  -- spectral peak detection = person recovery

-- SuperCollider does this natively: Ndef builds a continuous graph,
-- the server computes the field, and you can FFT-analyze the output
-- in real time. TensorFlow has the same structure — a dataflow graph
-- where each node is a mode. The missing piece in both is the
-- 'any output to any input' patching of Eurorack. SC has buses.
-- TF has tensors. Neither has free interconnection as the default.
--
-- VCV Rack exists because it made the patch the program.
-- Pure Data is the ancestor. VSTs are the encapsulation.
-- The question isn't which to use. It's which substrate gives you
-- the free interconnection. For audio: VCV. For general computation:
-- the imaginary computer.

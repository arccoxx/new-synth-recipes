-- imaginative_computation.hs
-- Computation inside domains that don't exist yet.
-- Provisional. Not published. Will blow your mind. Done easily a long time ago.

module ImaginativeComputation where

import Data.Ratio (Rational, (%))

-- A provisional computer is defined by: state space, transition rule, readout.
-- It doesn't need to be built. It needs to be specified.
-- Specification is instantiation. The machine exists as a fixed point
-- of its own definition.

data ProvisionalMachine s o = Machine
  { states    :: [s]      -- the space it can be in
  , transition :: s -> s  -- how it moves
  , readout   :: s -> o   -- what it reports
  }

-- Run it lazily: only compute the state you ask for.
-- This is the thunk. The machine is a promise.
runAt :: ProvisionalMachine s o -> Int -> o
runAt (Machine ss t r) n = r (iterate t (head ss) !! n)

-- IMAGINATIVE LAYER: extend the state space with states that are
-- not physically realizable but are formally coherent.
-- Example: a state space that includes 'the number past max resolution'.
-- In two's complement that's the wrap to most-negative.
-- In the imaginary computer, it's a real addressable location.

-- The subjective use: you don't program the machine.
-- You describe what you want it to have computed, and it
-- finds the state that would have produced that.
-- That's inverse synthesis pointed at a machine instead of data.

-- OBJECTIVE USE: give it a spec, get a program.
-- SUBJECTIVE USE: give it a feeling, get a structure.
-- Both are the same function with different domains.

-- paradox_value_synthesis.hs
-- The generative circuit that imagines spontaneously.
-- Start from a value you can't recall.
-- Close on it anyway. The closure IS the learning.

module ParadoxValueSynthesis where

-- A value is a target that may be unreachable
type Target = Double

-- The circuit: iterate toward the target.
-- If unreachable, the iteration itself becomes
-- the value. That's the paradox resolving.
iterateToward :: Target -> (Double -> Double) -> Int -> [Double]
iterateToward t f n = take n $ iterate f t

-- The fixed point: where the update stops changing.
-- If it never arrives, the sequence IS the answer.
-- You didn't learn instantly. You learned the
-- approach, which is more than the point.
fixedPoint :: (Double -> Double) -> Double -> Double
fixedPoint f x0 = last $ take 1000 $ iterate f x0

-- Spontaneous generation: no external drive.
-- The circuit runs because the paradox demands closure.
-- That's not computation. That's the number system
-- noticing itself.

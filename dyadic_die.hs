-- dyadic_die.hs
-- Dyadic distribution: the before-after protocol with continuum slopes.
-- A dyadic rational is m / 2^n. The set of all dyadics is dense in R,
-- uniformly spaced at each depth n. This file treats the dyadic lattice
-- as a generative computation: not stored, produced on demand.

module DyadicDie where

import Data.Ratio

-- A dyadic at depth n: numerator m, denominator 2^n
data Dyadic = Dyadic { depth :: Int, numer :: Integer }

-- Value of a dyadic
value :: Dyadic -> Rational
value (Dyadic n m) = fromInteger m % (2 ^ n)

-- Midpoint between two dyadics (bilinear crossing)
midpoint :: Dyadic -> Dyadic -> Dyadic
midpoint a b = Dyadic (depth a + 1) (numer a * 2 + numer b)

-- BEFORE-AFTER PROTOCOL
-- The wave sits between before and after. It experiences a discontinuity
-- at the split. Resolution: intermerge across the cross-section.
-- Each stepwise position is a dyadic; the intermerge is the midpoint
-- lattice filling in. Bilinear in space, the slope is the continuum.

-- Generate the dyadic filling between two endpoints at max depth
fill :: Dyadic -> Dyadic -> Int -> [Dyadic]
fill a b maxDepth
  | depth a >= maxDepth = [a, b]
  | otherwise = fill a mid maxDepth ++ fill mid b maxDepth
  where mid = midpoint a b

-- LAZY GENERATIVE COMPUTATION
-- The dyadic system is not synthesized; it is generated.
-- Haskell's laziness is the one-to-one mapping: the thunk is the
-- dyadic, resolved only when read. The computation is the object.

-- Infinite dyadic sequence from 0, each step a midpoint descent
-- This is a coinductive stream: never fully realized, always available.
stream :: [Dyadic]
stream = go (Dyadic 0 0) (Dyadic 0 1)
  where go a b = a : go b (midpoint a b)

-- Read the nth term (O(n) descent, O(1) per step)
readStream :: Int -> Dyadic
readStream n = stream !! n

-- BINARY SPLIT AS SINGULAR DIVISION
-- One thing, positive or negative: bigger or smaller, points one way or not.
-- Continuous version: a dyadic slope instead of a digit sign.
-- The before-after array is exactly this: each link is a signed dyadic step.

data Sign = Before | After deriving (Eq, Show)

-- A signed dyadic step: direction + magnitude
data Step = Step { sign :: Sign, dy :: Dyadic }

-- Walk the before-after array backward or forward
walk :: [Step] -> Dyadic -> Dyadic
walk [] pos = pos
walk (Step Before d : rest) pos = walk rest (Dyadic (depth pos + depth d) (numer pos * 2^depth d - numer d))
walk (Step After  d : rest) pos = walk rest (Dyadic (depth pos + depth d) (numer pos * 2^depth d + numer d))

-- TEST: midpoint of 0 and 1 at depth 3 should be 1/2
testMid :: Bool
testMid = value (midpoint (Dyadic 0 0) (Dyadic 0 1)) == 1 % 2

-- TEST: fill 0..1 at depth 2 gives 5 points: 0, 1/4, 1/2, 3/4, 1
testFill :: Bool
testFill = map value (fill (Dyadic 0 0) (Dyadic 0 1) 2) == [0, 1%4, 1%2, 3%4, 1]

main :: IO ()
main = do
  putStrLn $ "midpoint test: " ++ show testMid
  putStrLn $ "fill test: " ++ show testFill
  putStrLn $ "stream[0] = " ++ show (value (readStream 0))
  putStrLn $ "stream[7] = " ++ show (value (readStream 7))

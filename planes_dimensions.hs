-- planes_dimensions.hs
-- From unit sphere to line to plane to nested systems.
-- They intercompose along their simplest dimension:
-- their axes. Lines meet from either side.
-- Symmetrical generative distribution:
-- all positives to the right, all negatives to the left.

module PlanesDimensions where

-- A dimension is an axis with a sign
data Dim = Dim { axis :: Int -> Double, sign :: Double }

-- The line: one dimension, symmetrized
line :: [Dim]
line = [Dim id 1, Dim (negate . id) (-1)]

-- The plane: two lines crossed
plane :: [[Dim]]
plane = [line, map (\d -> d { sign = - sign d }) line]

-- The sphere: all planes nested on a common center
sphere :: Int -> [[Dim]]
sphere n = take n $ iterate rotate plane
  where rotate = map (map (\d -> d { axis = \i -> axis d (i + 1) }))

-- Signage: the separator between plus and minus
-- isn't a point. It's the involution that flips sign.
-- Zero is where the involution fixes.
zero :: Double
zero = 0

-- What are numbers counting towards?
-- Not a destination. A direction.
-- Different bases don't hide different numbers.
-- They hide different *directions*.
-- Binary: powers of 2. Ternary: powers of 3.
-- Triplets: 3:2 ratios. Not halvings.
-- You can't divide 8 into thirds evenly.
-- That's not a bug. That's the ternary axis
-- telling you it doesn't go that way.
ternarySplit :: Int -> [Double]
ternarySplit n = [fromIntegral i / fromIntegral n | i <- [0..n]]

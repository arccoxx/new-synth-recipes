-- matril_math.hs
-- Matrix-continuum mathematics.
-- The most obvious way to implement everything in CS:
-- declare a continuum, declare its axes, and the
-- interrelations compute themselves.

module MatrilMath where

-- An axis is a generator over a dimension
type Axis = Int -> Double

-- A matrix is axes composed along system coordinates
type Matrix = [Axis]

-- Span of all moments across all moments:
-- a matrix where rows are times and columns are positions
type Span = [[Double]]

-- Build a span from axes
spanOf :: Matrix -> Int -> Span
spanOf axes n = [[a i | a <- axes] | i <- [0..n-1]]

-- Order resolution: which moments come when
-- across all dimensions simultaneously
orderOf :: Span -> [(Int, [Double])]
orderOf s = zip [0..] s

-- The relativity move: each axis has its own clock.
-- Computations order themselves relative to their
-- own internal processes. Self-synthesizing.
relativize :: Span -> (Int -> Double) -> Span
relativize s clock = [[v * clock i | v <- row] | (i, row) <- orderOf s]

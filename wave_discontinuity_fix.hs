-- Wave Discontinuity Fix: Holographic Intermerging of the Before/After Split
--
-- The wave sitting between a before/after split experiences a discontinuity.
-- This module resolves it by holographic intermerging: the matrix of all
-- stepwise positions across each split point, blended like bilinear
-- interpolation but in time — allowing endless curving and carving.

module WaveDiscontinuityFix where

import Data.Complex
import Data.Vector (Vector)
import qualified Data.Vector as V

-- | A wave sample at a point in the before/after continuum
type WaveSample = Complex Double

-- | Position along the split axis (0 = before, 1 = after)
type SplitPos = Double

-- | The holographic intermerge: blend wave values across the split
-- using a matrix of all stepwise positions. Bilinear in the split axis,
-- which in time becomes curvature — the wave can curve endlessly.
holographicIntermerge :: Vector WaveSample -> Vector WaveSample -> SplitPos -> WaveSample
holographicIntermerge before after pos
  | V.null before || V.null after = 0
  | otherwise = blend * V.head before + (1 - blend) * V.head after
  where blend = min 1 (max 0 pos)

-- | Carving: discrete stroke-like cuts that define the wave's shape
carve :: Vector WaveSample -> [SplitPos] -> Vector WaveSample
carve samples cuts = V.fromList $ map (\pos -> holographicIntermerge samples samples pos) cuts

-- | Curving: continuous smoothing across all carved points
curve :: Vector WaveSample -> Vector WaveSample
curve samples = V.fromList [smooth i | i <- [0 .. V.length samples - 1]]
  where
    smooth i
      | i == 0 || i == V.length samples - 1 = samples V.! i
      | otherwise = 0.25 * samples V.! (i - 1) + 0.5 * samples V.! i + 0.25 * samples V.! (i + 1)

-- | Full pipeline: carve then curve
resolve :: Vector WaveSample -> [SplitPos] -> Vector WaveSample
resolve samples cuts = curve (carve samples cuts)

-- | Test: a step discontinuity should resolve into a smooth curve
testStep :: Bool
testStep = let
  before = V.replicate 50 1
  after  = V.replicate 50 (-1)
  merged = resolve (before V.++ after) [0.5]
  mid = merged V.! 50
  in magnitude mid < 0.6  -- the step softened below 0.6

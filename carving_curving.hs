-- Carving, Curving: The Interlude Between Integrations
--
-- Carving = discrete cuts that define shape (stroke definitions).
-- Curving = continuous smoothing that lets the form bend endlessly.
-- Together they are the interlude: the wave spreading over its time
-- of arrival or transmission, the piece between violin integral signs.
--
-- Cursive is this interlinkage along stroke definitions and stroke
-- simplicities that basically draws itself. Einstein and Turing both
-- synthesized from technical drawing manuals — the same gesture.

module CarvingCurving where

import Data.List (sort)

-- | A stroke: a directed cut from one point to another
data Stroke = Stroke
  { start :: (Double, Double)
  , end   :: (Double, Double)
  } deriving (Show, Eq)

-- | Carving: apply a sequence of strokes to a blank field.
-- Each stroke is a simple directed segment — stroke simplicity.
carveField :: [(Double, Double)] -> [Stroke] -> [(Double, Double)]
carveField field strokes = nub $ field ++ concatMap strokePoints strokes
  where
    strokePoints (Stroke (x1,y1) (x2,y2)) = [(x1,y1), (x2,y2)]
    nub = foldr (\x xs -> if x `elem` xs then xs else x:xs) []

-- | Curving: smooth a polyline by averaging adjacent vertices.
-- This is the continuous limit of carving — the form can bend endlessly.
curveField :: [(Double, Double)] -> [(Double, Double)]
curveField pts
  | length pts < 3 = pts
  | otherwise = (head pts) : [avg (pts!!(i-1)) (pts!!i) (pts!!(i+1)) | i <- [1..length pts-2]] ++ [last pts]
  where avg a b c = ((fst a+fst b+fst c)/3, (snd a+snd b+snd c)/3)

-- | The interlude: the gap between departure and arrival.
-- In time, this is the transmission delay. In space, the stroke width.
interlude :: Stroke -> Double
interlude (Stroke (x1,y1) (x2,y2)) = sqrt ((x2-x1)^2 + (y2-y1)^2)

-- | Cursive: chain strokes so each end connects to the next start.
-- The drawing draws itself — each stroke is a continuation.
cursiveChain :: [Stroke] -> [Stroke]
cursiveChain [] = []
cursiveChain [s] = [s]
cursiveChain (s:ss) = s : relink s ss
  where
    relink _ [] = []
    relink prev (s:rest) = s' : relink s' rest
      where s' = Stroke (end prev) (end s)  -- snap start to previous end

-- | Full pipeline: carve, curve, then cursive-chain
resolve :: [(Double, Double)] -> [Stroke] -> [(Double, Double)]
resolve field strokes = curveField (carveField field (cursiveChain strokes))

-- | Test: a carved field should smooth under curving
testCarve :: Bool
testCarve = let
  field = [(0,0), (1,1), (2,0), (3,1), (4,0)]
  strokes = [Stroke (0,0) (4,0), Stroke (1,1) (3,1)]
  result = resolve field strokes
  in length result >= length field

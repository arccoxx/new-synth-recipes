-- generative_hash_map.hs
-- A hash map whose keys are generated, not stored.
-- The table doesn't exist until you query it.
-- Query = projection. The best arrangement emerges from
-- the query distribution itself.

module GenerativeHashMap where

import Data.Map (Map)
import qualified Data.Map as M

-- A generative key: an index into an implicit continuum
type GenKey = Int

-- The hash function IS the generator
hash :: GenKey -> String
hash k = show (k * 2654435761 `mod` 2^32)

-- Lookup resolves on demand. Nothing stored.
lookupGen :: GenKey -> Maybe String
lookupGen k | k >= 0 = Just (hash k)
            | otherwise = Nothing

-- The super-table: every key resolves to its own definition
-- in order. Sequence = number line. Number line = generator.
superTable :: [String]
superTable = map hash [0..]

-- Sequencing: background load while foreground renders
-- like DNS prefetching. The table fills as frames demand.
prefetch :: Int -> [String]
prefetch n = take n superTable

-- Continuum version: keys are reals, resolution is sampling
continuumLookup :: Double -> String
continuumLookup x = hash (floor (x * 1000))

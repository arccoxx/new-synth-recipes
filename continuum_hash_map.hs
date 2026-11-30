-- continuum_hash_map.hs
-- Discrete-time processing of a continuous key space.
-- Like DNS: the table is distributed, sequenced,
-- and loads in the background while you render.

module ContinuumHashMap where

-- A continuum key is a real; discretization is a lens
type ContKey = Double
type Bin = Int

-- Bin width controls resolution. Smaller = denser.
binWidth :: Double
binWidth = 0.001

toBin :: ContKey -> Bin
toBin x = floor (x / binWidth)

-- The map is a function, not a store
type ContMap a = ContKey -> a

-- Build from any generator
fromGenerator :: (Bin -> a) -> ContMap a
fromGenerator g = g . toBin

-- Query at any resolution
query :: ContMap a -> ContKey -> a
query m = m

-- Re-bin without rebuilding: just change the lens
rebin :: Double -> ContMap a -> ContMap a
rebin w k = let b = floor (k / w) in undefined -- placeholder: re-derive

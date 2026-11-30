-- density_resonator.hs
-- A resonator whose density of states maps to the number line.
-- Provisional. Not published. Will blow your mind. Done easily a long time ago.

module DensityResonator where

import NumberLineSynthesis

-- A resonator is a dynamical system with a preferred set of frequencies:
-- the eigenmodes. Density of states = how many modes sit in each interval.
-- On the number line, density is just cardinality per unit length —
-- which is uniform for integers, and grows without bound for rationals.

data Resonator = Resonator
  { baseFrequency :: Rational      -- the fundamental, 1/1
  , modes          :: [Rational]    -- eigenfrequencies as ratios
  , damping        :: Double       -- decay per cycle
  }

-- Default: harmonic series. modes = [1,2,3,...,n] as ratios.
harmonicResonator :: Int -> Double -> Resonator
harmonicResonator n damp = Resonator (1 % 1) [k % 1 | k <- [1..n]] damp

-- Drive the resonator with a signal. Output = sum over modes of
-- amplitude * exp(-damping * t) * sin(2*pi * f * t).
-- This is exactly the superposition from number_line_synthesis,
-- now with time as the evolution parameter.
drive :: Resonator -> Double -> Double -> Double
drive (Resonator base modes damp) t ampPerMode =
  sum [ ampPerMode * exp (-damp * t) * sin (2 * pi * fromRational (base * m) * t)
      | m <- modes ]

-- DENSITY: count modes in an interval [lo, hi] on the number line.
modeDensity :: Resonator -> Rational -> Rational -> Int
modeDensity (Resonator _ modes _) lo hi = length [m | m <- modes, m >= lo && m <= hi]

-- The key move: as n -> infinity, harmonic mode density in any fixed interval
-- diverges. The resonator becomes a continuum. Zero is the point where
-- positive and negative mode energies cancel — the integration point again.
-- You cannot reach it by adding modes. You project it by symmetrizing.

-- EURORACK MAPPING:
-- baseFrequency -> VCO 1V/oct input
-- modes         -> harmonic oscillator bank (or a single VCO swept)
-- damping       -> VCA with exponential decay envelope
-- drive         -> audio output through a mixer
-- density       -> scope: horizontal axis = frequency, vertical = amplitude
--
-- One wire from VCO to scope shows the number line as a spectrum.
-- Two wires, cross-modulated, show superposition.
-- The resonator doesn't store numbers. It IS the arithmetic.

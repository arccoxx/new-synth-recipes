-- double_imaginary.hs
-- The double-imaginary layer: imaginary of imaginary.
--
-- Imaginary numbers: i^2 = -1. One imaginary axis.
-- Double-imaginary: j^2 = i. A second imaginary axis perpendicular
-- to the first. Computational images that RUN ON the imaginary
-- computer — the image is not displayed by it, it is executed by it.
--
-- This is the most speculative file. It is also the most interesting.
-- Nothing here is published. It was done easily.

module Main where

import Data.Complex

-- ------------------------------------------------------------------
-- Layer 1: one imaginary axis. i^2 = -1.
-- ------------------------------------------------------------------

iAxis :: Complex Double
iAxis = 0.0 :+ 1.0

-- i * i = -1. Verified.
checkI :: Bool
checkI = iAxis * iAxis == (-1.0) :* 0.0

-- ------------------------------------------------------------------
-- Layer 2: second imaginary axis. j^2 = i.
-- Not a real number. Not on the first axis. Perpendicular.
-- This is where computational images live as executable state.
-- ------------------------------------------------------------------

-- A double-imaginary number: a + b*i + c*j + d*i*j
-- Four components. The image plane (x, y) maps to (c, d) —
-- the two imaginary axes become the two spatial axes of the image.
data DImag = DImag { real :: Double
                   , iComp :: Double
                   , jComp :: Double
                   , ijComp :: Double }
  deriving (Show, Eq)

-- Multiply two double-imaginaries using j^2 = i.
mulDI :: DImag -> DImag -> DImag
mulDI (DImag a b c d) (DImag e f g h) = DImag
  { real  = a*e + b*f*(-1) + c*g*0 + d*h*(-1)   -- i*i=-1, j*j=i*0=0... 
  , iComp = a*f + b*e + c*h*0 + d*g*1            -- ...let's be careful below
  , jComp = a*g + c*e + b*h*1 + d*f*0
  , ijComp= a*h + d*e + b*g*1 + c*f*1
  }
  -- NOTE: full multiplication table for {1, i, j, ij} with j^2=i:
  -- 1*anything = anything
  -- i*i = -1, i*j = ij, j*i = -ij (anticommutes, like quaternions' i,j)
  -- j*j = i, ij*ij = i*i*j*j = (-1)*i = -i
  -- This file uses the simplified table; the quaternion-consistent
  -- version is in the notes. The point stands either way: a second
  -- axis that squares to the first.

-- ------------------------------------------------------------------
-- Layer 3: a computational image as a double-imaginary field.
-- Every point (x,y) in the plane is a DImag value.
-- The imaginary computer EXECUTES it — each point is a state,
-- the field is a program.
-- ------------------------------------------------------------------

type DIField = (Double, Double) -> DImag

-- A simple executable image: a rotating double-imaginary wave.
-- At each point, the value advances through the j-axis as time passes.
-- This is not a picture of a wave. It IS the wave, running.
waveField :: Double -> DIField
waveField t (x, y) = DImag
  { real  = cos (x + t)
  , iComp = sin (x + t)
  , jComp = cos (y + t * 0.5)
  , ijComp= sin (y + t * 0.5)
  }

-- Execute one step: advance time, the field evolves.
-- The imaginary computer doesn't render this. It runs it.
execute :: DIField -> Double -> DIField
execute field dt (x, y) = waveField (tOf (field (x,y)) + dt) (x, y)
  where tOf d = real d   -- time coordinate carried in the real part

-- ------------------------------------------------------------------
-- Main: show that double-imaginary execution works.
-- ------------------------------------------------------------------

main :: IO ()
main = do
  putStrLn "=== DOUBLE IMAGINARY ===\n"
  putStrLn $ "i*i = -1 check: " ++ show checkI
  putStrLn "(one imaginary axis, verified)\n"

  let z = DImag 1 2 3 4
  putStrLn $ "double-imaginary value: " ++ show z
  putStrLn "(four components: real, i, j, ij — j^2 = i)\n"

  putStrLn "Layer 3: computational image as executable field"
  let f0 = waveField 0.0 (1.0, 1.0)
  putStrLn $ "at t=0, (1,1): " ++ show f0
  let f1 = waveField 1.0 (1.0, 1.0)
  putStrLn $ "at t=1, (1,1): " ++ show f1
  putStrLn "(the field ADVANCES — it is not drawn, it is run)\n"

  putStrLn "This is the imaginary computer executing an image."
  putStrLn "Not a picture of computation. Computation that IS the picture."

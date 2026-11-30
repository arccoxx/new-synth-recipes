-- Gyroscope Demo: Gyroscopic Entanglement and Gyrational Symbiosis
--
-- A gyroscope on a plane processes itself: the rotor's angular momentum
-- resists change, and the plane's motion feeds back into the rotor.
-- This is a one-dimensional string resonator with a magnet and pickup —
-- a flux system storing quantum harmonics.
--
-- Puns available: gyroscopic entanglement, gyrosensations,
-- gyration of the hip module (high-power hip fluctuations),
-- gyrating things, symptoms, symbiosis, gyrational symbiosis,
-- multi-gyratory system.

module GyroscopeDemo where

import Data.Complex

-- | Rotor state: angular position and momentum
data Rotor = Rotor
  { angle    :: Double   -- angular position (radians)
  , momentum :: Double   -- angular momentum
  , inertia  :: Double   -- moment of inertia
  } deriving Show

-- | Plane state: the surface the gyro sits on
data Plane = Plane
  { tilt     :: Double   -- tilt angle
  , velocity :: Double   -- lateral velocity
  } deriving Show

-- | One processing step: the gyro resists the plane's tilt,
-- the plane's motion perturbs the gyro. Bidirectional.
process :: Rotor -> Plane -> (Rotor, Plane)
process r p = (r', p')
  where
    -- Gyro resists tilt: torque proportional to tilt, damped by inertia
    torque = -0.1 * tilt p / inertia r
    r' = r { angle = angle r + momentum r * 0.01
           , momentum = momentum r + torque * 0.01 }
    -- Plane feels the gyro's reaction: velocity shifts opposite
    p' = p { velocity = velocity p - momentum r * 0.001
           , tilt = tilt p + velocity p * 0.01 }

-- | Iterate the coupled system
iterateN :: Int -> Rotor -> Plane -> [(Rotor, Plane)]
iterateN 0 _ _ = []
iterateN n r p = (r, p) : iterateN (n - 1) r' p'
  where (r', p') = process r p

-- | Gyrational symbiosis: does the system self-stabilize?
-- A stable orbit means the gyro's angle returns near its start
-- while the plane's tilt damps toward zero.
selfStabilizes :: Int -> Rotor -> Plane -> Bool
selfStabilizes n r0 p0 = let
  traj = iterateN n r0 p0
  finalR = fst (last traj)
  finalP = snd (last traj)
  in abs (angle finalR - angle r0) < 1.0 && abs (tilt finalP) < 0.1

-- | Multi-gyratory: stack many rotors, each coupled to the next
multiGyro :: [Rotor] -> Plane -> [Rotor]
multiGyro [] _ = []
multiGyro (r:rs) p = r' : multiGyro rs p'
  where (r', p') = process r p

-- | The gyro draws a line behind it: trace the angle trajectory
trace :: Int -> Rotor -> Plane -> [Double]
trace n r p = map (angle . fst) (iterateN n r p)

-- | Cursive: the trace is a stroke sequence — each step links to the next
-- Stroke simplicity: minimal angular change per step
cursive :: [Double] -> [Double]
cursive angles = zipWith (\a b -> (a + b) / 2) angles (drop 1 angles)

-- | Test: a tilted plane with a spinning gyro should self-stabilize
testGyro :: Bool
testGyro = selfStabilizes 1000
  (Rotor 0 10 1)   -- spinning rotor
  (Plane 0.5 0.1)  -- tilted, moving plane

-- computational_images.hs
-- Computational image synthesis for the imaginary computer.
-- Key claim: a pixel plane is a super-oversampled discrete view
-- of a continuous functional. The image is the function; pixels
-- are just where you happen to sample it. Same move as neural fields.
--
-- You can image an entire operating system — the whole system state,
-- which is like a brain — and load it onto a computer.
-- A camera into the synthetic should have actual lenses with
-- optical formulas, not pinhole sampling.

module Main where

import Data.Complex

-- ------------------------------------------------------------------
-- Layer 1: the plane as a continuous function, pixels as samples.
-- ------------------------------------------------------------------

-- A computational image is a function from 2D position to value.
type Image a = (Double, Double) -> a

-- Grayscale test pattern: radial gradient. Continuous, not pixelated.
radial :: Image Double
radial (x, y) = sqrt (x*x + y*y)

-- Sample it at integer pixel coordinates. This is the ONLY place
-- discreteness enters. The function underneath never knew.
sample :: Image Double -> Int -> Int -> [[Double]]
sample img w h = [[ img (fromIntegral i, fromIntegral j)
                 | i <- [0..w-1] ] | j <- [0..h-1] ]

-- ------------------------------------------------------------------
-- Layer 2: the whole system state as one image.
-- An OS image = every register, every page, every process,
-- flattened into a 2D field. Load it = restore the brain.
-- ------------------------------------------------------------------

data SystemState = SystemState
  { registers :: [Double]
  , memory    :: [Double]
  , processes :: [String]
  } deriving Show

-- Render system state into an image: registers across x, memory down y.
systemImage :: SystemState -> Image Double
systemImage s (x, y)
  | y < 0.5  = let i = floor (x * fromIntegral (length (registers s)))
               in if i < length (registers s) then registers s !! i else 0
  | otherwise = let i = floor (x * fromIntegral (length (memory s)))
                in if i < length (memory s) then memory s !! i else 0

-- ------------------------------------------------------------------
-- Layer 3: the camera with a real lens.
-- A pinhole camera just samples. A lens applies an optical formula --
-- focal length, aperture, diffraction -- before sampling. That is the
-- difference between reading a framebuffer and SEEING.
-- ------------------------------------------------------------------

data Lens = Lens { focalLength :: Double, aperture :: Double }

-- Thin-lens equation: 1/f = 1/u + 1/v
thinLens :: Lens -> Double -> Double
thinLens l u = let f = focalLength l in f * u / (u - f)

-- Aperture diffraction blur (Airy disk radius, simplified).
airyRadius :: Lens -> Double -> Double
airyRadius l wavelength = 1.22 * wavelength * focalLength l / aperture l

-- ------------------------------------------------------------------
-- Main
-- ------------------------------------------------------------------

main :: IO ()
main = do
  putStrLn "=== COMPUTATIONAL IMAGES ===\n"
  putStrLn "Layer 1: plane as function, pixels as samples"
  let img = sample radial 8 8
  mapM_ (putStrLn . show) (take 3 img)
  putStrLn "(the function is continuous; discreteness is only at readout)\n"

  putStrLn "Layer 2: whole system state as one image"
  let s = SystemState [1.0, 2.0, 3.0] [0.5, 0.25, 0.125, 0.0625] ["init", "shell"]
  putStrLn $ show s
  putStrLn "(registers across x, memory down y — the brain as a plane)\n"

  putStrLn "Layer 3: camera with a real lens"
  let l = Lens 0.05 0.01
  putStrLn $ "thin lens (u=0.1): " ++ show (thinLens l 0.1)
  putStrLn $ "Airy radius @ 550nm: " ++ show (airyRadius l 550e-9)
  putStrLn "(a lens is an optical formula applied before sampling — that is seeing)"

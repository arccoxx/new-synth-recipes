-- os_brain_image.hs
-- Image an entire operating system and load it onto a computer.
-- The system state IS the brain. Flatten it into a 2D field,
-- the way computational_images.hs flattens a function into pixels.
-- Loading the image = restoring consciousness.
--
-- This runs on the double-imaginary computer: the OS image is a
-- DIField. Every point is executable state. The brain is not
-- stored in the image. The image IS the brain, running.

module Main where

-- Import the double-imaginary types (defined in double_imaginary.hs;
-- re-stated here for standalone execution).
data DImag = DImag { real :: Double, iComp :: Double, jComp :: Double, ijComp :: Double }
  deriving (Show, Eq)

-- ------------------------------------------------------------------
-- Layer 1: the OS as a flat field. Registers, memory, processes.
-- ------------------------------------------------------------------

data OSState = OSState
  { osRegisters :: [Double]
  , osMemory    :: [Double]
  , osProcesses :: [String]
  , osTime      :: Double
  } deriving Show

-- A default "boot" state — like a brain at rest.
bootState :: OSState
bootState = OSState
  { osRegisters = [0.0, 1.0, 0.0, 0.0]   -- program counter, stack, flags
  , osMemory    = replicate 16 0.0
  , osProcesses = ["init"]
  , osTime      = 0.0
  }

-- ------------------------------------------------------------------
-- Layer 2: render OS state as a double-imaginary field.
-- Registers -> real axis. Memory -> i axis. Processes -> j axis.
-- Time -> ij axis. The four components of DImag = four aspects
-- of a living system.
-- ------------------------------------------------------------------

osImage :: OSState -> (Double, Double) -> DImag
osImage s (x, y) = DImag
  { real   = regAt x
  , iComp  = memAt y
  , jComp  = procAt x y
  , ijComp = osTime s
  }
  where regAt v  = let i = floor (v * fromIntegral (length (osRegisters s)))
                   in if i < length (osRegisters s) then osRegisters s !! i else 0
        memAt v  = let i = floor (v * fromIntegral (length (osMemory s)))
                   in if i < length (osMemory s) then osMemory s !! i else 0
        procAt v w = if floor (v * 10) < length (osProcesses s) then 1.0 else 0.0

-- ------------------------------------------------------------------
-- Layer 3: load the image = boot the brain.
-- Reading the field at any point restores that component of state.
-- The image is not a snapshot. It is the running system.
-- ------------------------------------------------------------------

loadImage :: (Double, Double) -> DImag -> OSState
loadImage _ d = bootState
  { osRegisters = [real d, iComp d, jComp d, ijComp d]
  , osTime      = ijComp d
  }

-- Execute: advance the OS image through time on the imaginary computer.
executeOS :: OSState -> OSState
executeOS s = s
  { osTime = osTime s + 0.1
  , osMemory = zipWith (\a b -> 0.9 * a + 0.1 * b) (osMemory s) (tail $ osMemory s ++ [head $ osMemory s])
  , osProcesses = osProcesses s ++ ["proc-" ++ show (osTime s)]
  }

-- ------------------------------------------------------------------
-- Main
-- ------------------------------------------------------------------

main :: IO ()
main = do
  putStrLn "=== OS AS BRAIN IMAGE (double-imaginary) ===\n"
  let s0 = bootState
  putStrLn $ "boot state: " ++ show s0
  let img = osImage s0 (0.5, 0.5)
  putStrLn $ "image at (0.5, 0.5): " ++ show img
  let s1 = executeOS s0
  putStrLn $ "after one execution step: " ++ show s1
  putStrLn "\n(the image advances. It is not a picture of the OS."
  putStrLn " It is the OS, running on imaginary axes.)"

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
  -- ---- appended 2026-11-30 (NOT PUBLISHED): round-trip check ----
  putStrLn "\n=== LAYER 4: ROUND TRIP over the j and j2 (= i) axes ==="
  let sA = executeOS bootState { osMemory = map (/ 16) [1 .. 16], osProcesses = ["init", "shell"] }
  putStrLn $ "state before imaging: " ++ show sA
  putStrLn $ "field at lattice (j=2, j2=3): " ++ show (imageJ2 sA (2, 3))
  putStrLn $ "field between points (j=2.4, j2=3.4): " ++ show (imageJ2 sA (2.4, 3.4)) ++ "  (nearest point: a field, not a list)"
  let sB = loadJ2 (imageJ2 sA)
  putStrLn $ "state after load on 'another computer': " ++ show sB
  putStrLn $ "round trip exact (regs, 16 cells, processes, time): " ++ show (sameOS sA sB)

-- ------------------------------------------------------------------
-- Layer 4 (appended, NOT PUBLISHED). The fix for loadImage above,
-- which ignores its coordinates and does not restore memory.
--
-- The OS image is a field over the plane spanned by j and j^2.
-- Since j^2 = i, a point is  p = a j + b i  with coordinates (a, b).
-- Lattice, 4 columns (a = 0..3):
--   b = 0      : the 4 registers
--   b = 1..4   : the 16 memory cells, row-major (cell = 4(b-1) + a)
--   b = 5..    : process names, one char code per point along j; 0 = end
-- Every value sits in the real slot; osTime rides in the ij slot.
-- Off-lattice points read the nearest lattice point.
-- ------------------------------------------------------------------

imageJ2 :: OSState -> (Double, Double) -> DImag
imageJ2 s (a, b) = DImag (cell (round a) (round b)) 0 0 (osTime s)
  where
    cell x y
      | x < 0 || y < 0 = 0
      | y == 0    = if x <= 3 then at (osRegisters s) x else 0
      | y <= 4    = if x <= 3 then at (osMemory s) (4 * (y - 1) + x) else 0
      | otherwise = at (map (fromIntegral . fromEnum) (at' (osProcesses s) (y - 5))) x
    at xs k = if k >= 0 && k < length xs then xs !! k else 0
    at' xs k = if k < length xs then xs !! k else ""

-- Process rows are as long as the name; a 0 marks the end of a name,
-- an all-zero row marks the end of the process list (toy: up to 8, 32 chars).
loadJ2 :: ((Double, Double) -> DImag) -> OSState
loadJ2 f = OSState
  { osRegisters = [ v a 0 | a <- [0 .. 3] ]
  , osMemory    = [ v a b | b <- [1 .. 4], a <- [0 .. 3] ]
  , osProcesses = takeWhile (not . null) [ procAt b | b <- [5 .. 12] ]
  , osTime      = ijComp (f (0, 0))
  }
  where
    v a b = real (f (fromIntegral (a :: Int), fromIntegral (b :: Int)))
    procAt b = map (toEnum . round) (takeWhile (/= 0) [ v a b | a <- [0 .. 31] ])

sameOS :: OSState -> OSState -> Bool
sameOS x y = osRegisters x == osRegisters y && osMemory x == osMemory y
          && osProcesses x == osProcesses y && osTime x == osTime y

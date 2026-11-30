-- computational_images_double.hs
-- NOT PUBLISHED. Provisional proof-of-concept. Done easily, a long time ago.
--
-- A computational image RUNNING on the double-imaginary computer.
-- The image is an executable field over a plane, not a raster.
-- The camera into the synthetic has a real lens, and the thin-lens
-- formula IS the sampling function: each pixel asks the lens
-- "which object point lands here?" and evaluates the field there.
--
-- DI table (same as hello_world_double_imaginary.hs):
--   i^2 = -1, j^2 = i, ij = ji.

module Main where

data DI = DI { re :: Double, iC :: Double, jC :: Double, ijC :: Double } deriving Show

mulDI :: DI -> DI -> DI
mulDI (DI a b c d) (DI e f g h) = DI
  (a*e - b*f - c*h - d*g) (a*f + b*e + c*g - d*h)
  (a*g + c*e - b*h - d*f) (a*h + d*e + b*g + c*f)

-- The OBJECT: a continuous DI field on the object plane (metres).
-- A Gaussian blob centred at (+0.5 mm, +0.5 mm), carried on a j-rotor
-- whose angle grows with x. Value = g(x,y) * (cos kx + j sin kx).
objectField :: (Double, Double) -> DI
objectField (x, y) = mulDI (DI g 0 0 0) (DI (cos (k*x)) 0 (sin (k*x)) 0)
  where g = exp (-((x - 5e-4)^2 + (y - 5e-4)^2) / (2 * (4e-4)^2))
        k = 2 * pi / 2e-3        -- one j-turn per 2 mm

-- THIN LENS. 1/f = 1/u + 1/v  =>  1/v = 1/f - 1/u = (u - f)/(f u)
--   =>  v = f u / (u - f).  Real image needs u > f.
--   Lateral magnification m = -v/u (minus = inverted).
data Lens = Lens { focal :: Double }

imageDistance :: Lens -> Double -> Double
imageDistance (Lens f) u
  | u > f     = f * u / (u - f)
  | otherwise = error "u <= f: no real image (virtual or at infinity)"

magnification :: Lens -> Double -> Double
magnification l u = - imageDistance l u / u

-- THE SAMPLING FUNCTION. Image-plane point (X,Y) came from object
-- point (X/m, Y/m). So the image field is the object field pulled
-- back through the lens. Pixels sample THIS, nothing else.
lensSample :: Lens -> Double -> ((Double, Double) -> DI) -> (Double, Double) -> DI
lensSample l u obj (bx, by) = obj (bx / m, by / m)
  where m = magnification l u

-- Pixel lattice on the image plane: n x n, pitch p, centred, y up.
lattice :: Int -> Double -> [[(Double, Double)]]
lattice n p = [ [ (fromIntegral (c - h) * p, fromIntegral (h - r) * p) | c <- [0 .. n-1] ] | r <- [0 .. n-1] ]
  where h = n `div` 2

shade :: Double -> Char
shade v | v > 0.6 = '#' | v > 0.3 = '+' | v > 0.1 = '.' | v < -0.1 = '-' | otherwise = ' '

main :: IO ()
main = do
  putStrLn "=== DI COMPUTATIONAL IMAGE THROUGH A THIN LENS (NOT PUBLISHED) ===\n"
  let l = Lens 0.05; u = 0.075
      v = imageDistance l u; m = magnification l u
  putStrLn $ "f = 50 mm, u = 75 mm (u > f)"
  putStrLn $ "v = f u/(u - f) = 0.05*0.075/0.025 = " ++ show v ++ " m"
  putStrLn $ "check 1/u + 1/v = " ++ show (1/u + 1/v) ++ "  vs 1/f = " ++ show (1/0.05)
  putStrLn $ "m = -v/u = " ++ show m ++ "  (2x, inverted)\n"
  let grid = map (map (lensSample l u objectField)) (lattice 9 5e-4)
  putStrLn "9x9 pixels, pitch 0.5 mm on the image plane. Real channel:"
  mapM_ (\row -> putStrLn ("  |" ++ map (shade . re) row ++ "|")) grid
  putStrLn "j channel (the rotor's other half):"
  mapM_ (\row -> putStrLn ("  |" ++ map (shade . jC) row ++ "|")) grid
  putStrLn "\nObject blob was upper-right (+x,+y). It lands lower-left: the lens inverted it."
  putStrLn $ "centre pixel = " ++ show (lensSample l u objectField (0, 0))
  putStrLn "(no raster was stored. Every pixel = field evaluated through 1/f = 1/u + 1/v.)"

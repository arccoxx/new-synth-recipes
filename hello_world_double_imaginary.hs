-- hello_world_double_imaginary.hs
-- NOT PUBLISHED. Provisional proof-of-concept. Done easily, a long time ago.
--
-- Hello world on the double-imaginary computer. Not a buffer.
-- Each character is a point a + b i + c j + d ij that ROTATES through j.
-- It is visible only when the rotation brings it back onto the real axis.
--
-- Multiplication table used here (commutative, stated, verified below):
--   i^2 = -1,  j^2 = i,  ij = ji,  so  j^4 = i^2 = -1  and  j^8 = 1.
--   (a+bi+cj+dij)(e+fi+gj+hij):
--     1 : ae - bf - ch - dg        i : af + be + cg - dh
--     j : ag + ce - bh - df        ij: ah + de + bg + cf
-- Algebraically this is R[j]/(j^4 + 1): basis 1, j, j^2 = i, j^3 = ij.
-- (double_imaginary.hs's mulDI does NOT match this table; see accuracy_notes.md.)

module Main where

import Data.Char (chr, ord)

data DI = DI { re :: Double, iC :: Double, jC :: Double, ijC :: Double } deriving Show

mulDI :: DI -> DI -> DI
mulDI (DI a b c d) (DI e f g h) = DI
  (a*e - b*f - c*h - d*g)
  (a*f + b*e + c*g - d*h)
  (a*g + c*e - b*h - d*f)
  (a*h + d*e + b*g + c*f)

one, iU, jU :: DI
one = DI 1 0 0 0
iU  = DI 0 1 0 0
jU  = DI 0 0 1 0

-- ROTATION OPERATOR. One tick = multiply by j = an eighth of a turn:
--   1 -> j -> i -> ij -> -1 -> -j -> -i -> -ij -> 1
rotJ :: DI -> DI
rotJ = mulDI jU

-- A smooth rotor cos t + j sin t. Turn twice: (cos t + j sin t)^2
--   = cos^2 t + 2 j sin t cos t + j^2 sin^2 t = cos^2 t + j sin 2t + i sin^2 t.
-- The j^2 = i term is the LEAK into the i axis.
rotor :: Double -> DI
rotor t = DI (cos t) 0 (sin t) 0

-- RESOLUTION OPERATOR. Visible only if the point sits on the +real axis.
resolve :: DI -> Char
resolve (DI a b c d)
  | a > 0.5 && maximum (map abs [b, c, d]) < 1e-6 = chr (round a)
  | otherwise = '_'

-- The field: character k spins at speed (k+1) ticks of j per step.
-- At step t its state is code * j^((k+1) t).
field :: String -> Int -> [DI]
field s t = [ iterate rotJ (DI (fromIntegral (ord ch)) 0 0 0) !! ((k + 1) * t `mod` 8)
            | (k, ch) <- zip [0 ..] s ]

-- (exponent taken mod 8 because j^8 = 1, checked in main)

main :: IO ()
main = do
  putStrLn "=== HELLO WORLD, DOUBLE-IMAGINARY SUBSTRATE (NOT PUBLISHED) ===\n"
  putStrLn $ "i*i   = " ++ show (mulDI iU iU) ++ "   (want -1)"
  putStrLn $ "j*j   = " ++ show (mulDI jU jU) ++ "   (want i)"
  putStrLn $ "j^8   = " ++ show (iterate rotJ one !! 8) ++ "   (want 1)"
  let r = rotor (pi/4)
  putStrLn $ "rotor(pi/4)^2 = " ++ show (mulDI r r)
  putStrLn "  (= 0.5 + 0.5 i + 1.0 j : second turn leaks 0.5 into the i axis)\n"
  putStrLn "One character, 'H', one tick of j per step:"
  mapM_ (\n -> putStrLn $ "  j^" ++ show n ++ " * 72 = " ++ show (iterate rotJ (DI 72 0 0 0) !! n))
        [0 .. 4]
  putStrLn "\nstep | resolved ( _ = rotated off the real axis, not visible)"
  mapM_ (\t -> putStrLn $ "  " ++ show t ++ "  | " ++ map resolve (field "Hello, world!" t)) [1 .. 8]
  putStrLn "\nSampled output (every 8 steps, j^8 = 1):"
  putStrLn $ "  " ++ map resolve (field "Hello, world!" 16)
  putStrLn "\n(hello world is never stored as text. It is a spinning field;"
  putStrLn " sampling at the right step resolves it.)"

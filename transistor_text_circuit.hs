-- transistor_text_circuit.hs
-- NOT PUBLISHED. Provisional proof-of-concept. Done easily, a long time ago.
-- ("transcriber" = transistor.)  transistor_circuit.hs is left as is; this is the loop it lacked.
--
-- Self-hosting loop, no external program:
--   text  ->  transistors (one per char)  ->  provisional program
--         ->  run on the double-imaginary machine  ->  program text  ->  text ...
--
-- Transistor abstraction (NMOS, square law, saturation):
--   gate voltage  Vg = code(char) / 32  volts
--   off if Vg <= Vth = 2.5 V;  else Id = (k/2)(Vg - Vth)^2,  k = 2 mA/V^2
--   Lowercase letters (code >= 97, Vg >= 3.03 V) conduct. Capitals, spaces, punctuation don't.
-- Each conducting transistor emits one op, chosen by code mod 4:
--   0 -> 'p' (times j)   1 -> 'i' (times i)   2 -> 'n' (plus 1)   3 -> 'm' (times -1)
-- The program is written in lowercase, so it can be fed back as text.

module Main where

import Data.Char (ord)

data DI = DI { re :: Double, iC :: Double, jC :: Double, ijC :: Double } deriving (Show, Eq)

mulDI :: DI -> DI -> DI   -- i^2 = -1, j^2 = i, ij = ji
mulDI (DI a b c d) (DI e f g h) = DI
  (a*e - b*f - c*h - d*g) (a*f + b*e + c*g - d*h)
  (a*g + c*e - b*h - d*f) (a*h + d*e + b*g + c*f)

vth, kn :: Double
vth = 2.5
kn  = 2e-3

gateV :: Char -> Double
gateV ch = fromIntegral (ord ch) / 32

drain :: Char -> Double          -- amps
drain ch = let v = gateV ch in if v <= vth then 0 else kn / 2 * (v - vth)^2

-- text field -> provisional program (only conducting transistors speak)
transcribe :: String -> String
transcribe = map op . filter ((> 0) . drain)
  where op ch = "pinm" !! (ord ch `mod` 4)

-- the double-imaginary machine
step :: DI -> Char -> DI
step s 'p' = mulDI (DI 0 0 1 0) s
step s 'i' = mulDI (DI 0 1 0 0) s
step s 'n' = s { re = re s + 1 }
step s 'm' = mulDI (DI (-1) 0 0 0) s
step s _   = s

run :: String -> DI
run = foldl step (DI 1 0 0 0)

main :: IO ()
main = do
  putStrLn "=== TEXT -> TRANSISTOR -> OWN PROGRAM -> DI MACHINE (NOT PUBLISHED) ===\n"
  let seed = "Let there be light"
  putStrLn $ "'a': Vg = " ++ show (gateV 'a') ++ " V, Id = " ++ show (drain 'a' * 1000) ++ " mA"
  putStrLn $ "'L': Vg = " ++ show (gateV 'L') ++ " V, Id = 0 (below Vth = 2.5 V)\n"
  let gens = take 5 (iterate transcribe seed)
  mapM_ (\(n, t) -> do
           putStrLn $ "pass " ++ show n ++ " text:    " ++ show t
           let prog = transcribe t
           putStrLn $ "       program: " ++ show prog
           putStrLn $ "       DI run:  " ++ show (run prog))
        (zip [0 :: Int ..] gens)
  let fixAt = [ n | (n, t) <- zip [0 :: Int ..] gens, transcribe t == t ]
  putStrLn $ "\nfixed point (text == its own program) first at pass: " ++ show (take 1 fixAt)
  putStrLn "(p->p, i->i, n->n, m->i: the op letters transcribe to themselves except m."
  putStrLn " Once m is gone the text IS its own code. The path closes."
  putStrLn " A closed path stops branching. Nothing was loaded from outside.)"

-- wire_single.hs
-- NOT PUBLISHED. Provisional proof-of-concept.
-- One wire, emitter A -> receiver B. Numbers for wire_diagram.md.
--
-- NOTE: here `im` is the ordinary engineering imaginary unit (im^2 = -1).
-- It is NOT the double-imaginary j of double_imaginary.hs.
--
-- Example line: one wire, radius a = 1 mm, height h = 10 m over a return
-- plane (earth, or the "far" field). For a << h:
--   L' = (mu0 / 2pi) ln(2h/a)      C' = 2pi eps0 / ln(2h/a)
--   Z0 = sqrt(L'/C') = (1/2pi) sqrt(mu0/eps0) ln(2h/a) ~= 60 ln(2h/a) ohm
-- With NO return plane at all (Tesla's case) h -> "distance to whatever
-- the field lines end on", so Z0 is only defined up to that log. Said, not hidden.

module Main where

import Data.Complex

mu0, eps0 :: Double
mu0  = 4 * pi * 1e-7
eps0 = 8.8541878128e-12

im :: Complex Double
im = 0 :+ 1

-- line constants for wire over plane
lPer, cPer :: Double -> Double -> Double
lPer a h = mu0 / (2*pi) * log (2*h/a)
cPer a h = 2*pi*eps0 / log (2*h/a)

-- step: Z0 = V+/I+ = omega L' / beta = sqrt(L'/C')
z0, beta, vp :: Double -> Double -> Double -> Double
z0   l c _ = sqrt (l / c)
beta l c w = w * sqrt (l * c)
vp   l c _ = 1 / sqrt (l * c)

-- phasors along the line, z = distance from A, Gamma referenced at z = 0
vz, iz :: Double -> Double -> Complex Double -> Double -> Complex Double
vz b _  g z = cis (-b*z) + g * cis (b*z)               -- V+ = 1
iz b zz g z = (cis (-b*z) - g * cis (b*z)) / (zz :+ 0)

-- time-average power through plane z: P = 1/2 Re(V I*)
pAvg :: Double -> Double -> Double -> Complex Double -> Double -> Double
pAvg vplus b zz g z = 0.5 * vplus^2 * realPart (vz b zz g z * conjugate (iz b zz g z))

-- closed form: P = |V+|^2 / (2 Z0) * (1 - |Gamma|^2)
pClosed :: Double -> Double -> Complex Double -> Double
pClosed vplus zz g = vplus^2 / (2*zz) * (1 - magnitude g ^ 2)

gammaOf :: Double -> Complex Double -> Complex Double
gammaOf zz zl = (zl - (zz :+ 0)) / (zl + (zz :+ 0))

main :: IO ()
main = do
  putStrLn "=== ONE WIRE, A -> B (NOT PUBLISHED) ===\n"
  let a = 1e-3; h = 10; f = 1e6; w = 2*pi*f
      l = lPer a h; c = cPer a h
      zz = z0 l c w; b = beta l c w; lam = 2*pi/b
  putStrLn $ "L' = " ++ show l ++ " H/m,  C' = " ++ show c ++ " F/m"
  putStrLn $ "Z0 = sqrt(L'/C') = " ++ show zz ++ " ohm  (60 ln(2h/a) = " ++ show (60 * log (2*h/a)) ++ ")"
  putStrLn $ "vp = " ++ show (vp l c w) ++ " m/s,  beta = " ++ show b ++ " rad/m,  lambda = " ++ show lam ++ " m"
  -- open end at B, line length lambda/4. Put Gamma at B: shift so z measured from A.
  let len = lam / 4
      gB  = 1 :+ 0                                 -- open end: Gamma_B = +1
      gA  = gB * cis (-2*b*len)                    -- same wave, referenced at z=0
  putStrLn $ "\nOpen end at B, length lambda/4 = " ++ show len ++ " m"
  putStrLn "z/len | |V| | |I|*Z0   (V+ = 1)"
  mapM_ (\k -> let z = k*len in
           putStrLn $ show k ++ " | " ++ show (round3 (magnitude (vz b zz gA z)))
                        ++ " | " ++ show (round3 (zz * magnitude (iz b zz gA z))))
        [0, 0.25, 0.5, 0.75, 1]
  putStrLn "-> I node / V antinode at B (open); V node / I antinode lambda/4 back at A."
  -- input impedance of lambda/4 open line: Zin = -im Z0 cot(beta len) -> 0
  let zin = - im * (zz :+ 0) * ((cos (b*len) / sin (b*len)) :+ 0)
  putStrLn $ "Zin = -j Z0 cot(beta l) = " ++ show (round3 (magnitude zin)) ++ " ohm  (series resonance)"
  -- net power, V+ = 100 V peak
  let vplus = 100
      zl    = 3000 :+ 0
      gL    = gammaOf zz zl * cis (-2*b*len)      -- Gamma_B moved to z = 0
  putStrLn "\nNet power A->B, V+ = 100 V peak:"
  putStrLn $ "|Gamma| = 1 (open, pure standing wave): P(z) = "
           ++ show (map (round3 . pAvg vplus b zz gA) [0, len/3, len/2, len]) ++ " W"
  putStrLn $ "|Gamma| = " ++ show (round3 (magnitude gL)) ++ " (3 kohm load): P(z) = "
           ++ show (map (round3 . pAvg vplus b zz gL) [0, len/3, len/2, len]) ++ " W"
           ++ "  closed form " ++ show (round3 (pClosed vplus zz gL)) ++ " W"
  -- capacitive return at the receiver: i = C dv/dt
  let cp = 10e-12; vpk = 1000
  putStrLn "\nReturn via receiver self-capacitance, Cp = 10 pF, 1 kV peak, 1 MHz:"
  putStrLn $ "i = C dv/dt -> |I| = w Cp V = " ++ show (round3 (w*cp*vpk*1000)) ++ " mA peak"
  let lres = 1 / (w*w*cp); rload = 50; vs = 10
  putStrLn $ "series L to resonate Cp: L = 1/(w^2 Cp) = " ++ show (round3 (lres*1000)) ++ " mH"
  putStrLn $ "at resonance I = Vs/R = " ++ show (vs/rload) ++ " A peak, P = I^2 R / 2 = "
           ++ show (round3 (0.5 * (vs/rload)^2 * rload)) ++ " W  (Vs=10 V peak, R=50 ohm)"
  putStrLn $ "voltage on Cp at resonance: |I|/(w Cp) = " ++ show (round3 ((vs/rload)/(w*cp))) ++ " V peak"
  putStrLn "\nDC: w = 0 -> i = C dv/dt = 0. No displacement return. One wire fails at DC."
  where round3 x = fromIntegral (round (x * 1000) :: Integer) / 1000 :: Double

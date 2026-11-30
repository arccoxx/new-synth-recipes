LiterateMath.lhs -- t8u deliverable 4: the literate math, item by item
======================================================================

Status: provisional, NOT PUBLISHED. Run: `runghc LiterateMath.lhs`.
Each section states Aidan's idea in his framing, then what is
standard (with a check the program runs), then a verdict:
TRUE / FALSE / OPEN / SPECULATIVE.

\begin{code}
module Main where

import Data.Complex
import Data.List (foldl', minimumBy)
import Data.Ord (comparing)
import Text.Printf (printf)
\end{code}

1. Shannon-Weaver orthogonality as directionality formation
-----------------------------------------------------------

Idea: the real axis alone cannot tell "forward" from "backward"; you
oppose the real projection with its negative anti-component, and the
imaginary axis is what separates the two. Waves live where the two
axes intersect.

Standard maths: a real signal cos(w t) = (e^{iwt} + e^{-iwt}) / 2 holds a
positive and a negative frequency with equal weight (Hermitian symmetry
X(-f) = conj X(f)): its spectrum has no direction of rotation. Adding
the imaginary (quadrature) part, i sin(w t) = i H[cos](t), gives the
analytic signal e^{iwt}, which keeps ONLY the positive frequency: one
sense of rotation. cos and sin are orthogonal over a period; that
orthogonality is what Shannon's 1949 sampling paper builds on
(orthogonal sample functions), and what I/Q radio uses.

Verdict: the maths is TRUE (analytic signal, Hilbert transform).
Calling it "directionality formation" is SPECULATIVE framing, but it
maps onto a real fact: direction of rotation (sign of frequency) needs
the imaginary axis. Note: "Shannon-Weaver" is the 1949 communication
model (source, channel, receiver, noise); the orthogonality fact is
Shannon's, not the Weaver half.

Why it is natural: e^{i theta} is the only continuous group map from
rotation angles to the unit circle; its two projections are cos and sin.
A wave is a rotation seen edge-on.

\begin{code}
dft :: [Complex Double] -> [Complex Double]
dft xs = [ sum [ x * cis (-2 * pi * fromIntegral (j * k) / n) | (j, x) <- zip [0 :: Int ..] xs ] / (n :+ 0) | k <- [0 .. length xs - 1] ]
  where n = fromIntegral (length xs)

sec1 :: IO ()
sec1 = do
  putStrLn "== 1. Real vs analytic signal, N = 64, 5 cycles =="
  let n = 64 :: Int
      ts = [ 2 * pi * 5 * fromIntegral j / fromIntegral n | j <- [0 .. n - 1] ] :: [Double]
      big s = [ k | (k, c) <- zip [0 :: Int ..] (dft s), magnitude c > 1e-9 ]
  putStrLn (" cos(5t) has bins: " ++ show (big [ cos t :+ 0 | t <- ts ]) ++ "  (5 and 64-5 = -5: both directions)")
  putStrLn (" e^{i5t} has bins: " ++ show (big [ cis t | t <- ts ]) ++ "  (only +5: one direction)")
  printf " orthogonality: mean of cos*sin over the period = %.1e\n"
    (sum [ cos t * sin t | t <- ts ] / fromIntegral n)
\end{code}

2. Fixed points as quadratic solutions
--------------------------------------

For x -> a x^2 + b x + c, a fixed point solves a x^2 + (b-1) x + c = 0:
x* = ((1-b) +- sqrt((b-1)^2 - 4ac)) / 2a. TRUE (algebra). It is stable
iff |2 a x* + b| < 1. Logistic f(x) = r x (1-x): x* = 0 and 1 - 1/r, with
f'(1 - 1/r) = 2 - r, so stable iff 1 < r < 3 (TRUE; period doubling at
r = 3). The golden ratio is the quadratic fixed point of x -> 1 + 1/x
(x^2 - x - 1 = 0).

\begin{code}
sec2 :: IO ()
sec2 = do
  putStrLn "\n== 2. Logistic fixed points ==" 
  mapM_ (\r -> do
    let xs = 1 - 1 / r
        orbit = iterate (\x -> r * x * (1 - x)) 0.2 !! 2000
    printf " r = %.2f: x* = %.6f, f'(x*) = %+.2f, orbit after 2000 steps = %.6f -> %s\n"
      r xs (2 - r) orbit (if abs (2 - r) < 1 then "converges to x*" else "does not settle on x*" :: String)) [2.5, 2.9, 3.2 :: Double]
\end{code}

3. Quantum computing and quadratic equations via squaring
---------------------------------------------------------

What is TRUE, precisely:
- Born rule: probability = |amplitude|^2, a quadratic form <psi|P|psi>.
  Amplitudes ADD first, then are squared, so cross terms (interference)
  appear: |a + b|^2 = |a|^2 + |b|^2 + 2 Re(a conj b).
- Grover's speedup is quadratic: ~ (pi/4) sqrt N queries vs ~N/2, and
  that is optimal for unstructured search (Bennett-Bernstein-Brassard-
  Vazirani 1997). See SimSuite.lhs Sim 1.
- Unitary evolution preserves the quadratic norm sum |a_i|^2 = 1.
What is FALSE: "quantum computing is solving quadratic equations".
Shor's algorithm is exponential-vs-subexponential, not quadratic, and
most quantum algorithms are linear algebra on amplitudes.

\begin{code}
sec3 :: IO ()
sec3 = do
  putStrLn "\n== 3. Two-path interference: p = |a + b|^2 with a = b e^{i phi} = 1/sqrt 2 =="
  mapM_ (\ph -> let a = (1 / sqrt 2) :+ 0; b = mkPolar (1 / sqrt 2) ph
                    p = magnitude (a + b) ^ (2 :: Int) / 2
                in printf " phi = %.2f rad: quantum p = %.4f, classical (add probabilities) = 0.5000\n" ph p) [0, pi / 2, pi :: Double]
\end{code}

4. Units as provisional quanta on the axis vs quanta between cells
------------------------------------------------------------------

Made concrete in WaveFix.lhs: the soft quantizer S has attracting
fixed points at the units n d and repelling fixed points at the cell
centres (n + 1/2) d. Verdict: the construction is TRUE (checked); the
reading "units are provisional quanta" is SPECULATIVE framing.

5. Arc planning and ray tracing as the universe's information propagation
--------------------------------------------------------------------------

Standard: light follows paths of stationary travel time (Fermat), i.e.
geodesics; in relativity, signals travel on null geodesics, so the
causal structure IS the set of possible information paths (TRUE).
Graphics ray tracing traces rays BACKWARD from the eye; Helmholtz
reciprocity says the reversed path is equally valid (TRUE). "The
universe computes by ray tracing" is SPECULATIVE.

6. Hyperbolic arcs (IBM Watson aesthetic, ArcGIS)
-------------------------------------------------

Standard: in the Poincare disk, geodesics are circular arcs meeting
the boundary at right angles; distance d = arcosh(1 + 2|u-v|^2 /
((1-|u|^2)(1-|v|^2))). ArcGIS (Esri GIS software) draws great-circle
"geodesic" arcs, which live on a sphere (positive curvature), not in
hyperbolic space (negative curvature). The IBM Watson visual identity
(2011) is a design choice; any hyperbolic reading is SPECULATIVE.

\begin{code}
sec6 :: IO ()
sec6 = do
  putStrLn "\n== 6. Arcs: hyperbolic (Poincare disk) vs spherical (great circle) =="
  let hyp (x1,y1) (x2,y2) = acosh (1 + 2 * ((x1-x2)^(2::Int) + (y1-y2)^(2::Int)) / ((1 - x1*x1 - y1*y1) * (1 - x2*x2 - y2*y2)))
  mapM_ (\r -> printf " disk distance 0 -> (%.2f,0) = %.3f (Euclidean %.2f)\n" r (hyp (0,0) (r,0) :: Double) r) [0.5, 0.9, 0.99 :: Double]
  let rad = (* (pi / 180))
      hav (la1, lo1) (la2, lo2) = 2 * 6371 * asin (sqrt (sin ((rad la2 - rad la1) / 2) ^ (2::Int)
                                    + cos (rad la1) * cos (rad la2) * sin ((rad lo2 - rad lo1) / 2) ^ (2::Int)))
  printf " great circle New York -> London = %.0f km (sphere R = 6371 km)\n" (hav (40.7128, -74.0060) (51.5074, -0.1278) :: Double)
\end{code}

7. Reverse trajectories
-----------------------

Idea: go to where something came from, then back, and you are where
it is headed. Standard: for time-reversible dynamics (Newtonian,
no friction), flipping all velocities retraces the path; flipping
twice restores the original motion (an involution). TRUE for
reversible systems and for symplectic integrators like velocity
Verlet (up to rounding). FALSE with dissipation, and for
non-invertible maps like 2x mod 1 (two pasts per present).

\begin{code}
sec7 :: IO ()
sec7 = do
  putStrLn "\n== 7. Pendulum, velocity Verlet: 10000 steps forward, flip v, 10000 back =="
  let h = 0.01
      acc q = negate (sin q)
      vv (q, p) = let p' = p + h / 2 * acc q; q' = q + h * p'; p'' = p' + h / 2 * acc q' in (q', p'')
      run n s = foldl' (\x _ -> vv x) s [1 .. n :: Int]
      start = (1.0, 0.0) :: (Double, Double)
      (q1, p1) = run 10000 start
      (q2, p2) = run 10000 (q1, negate p1)
  printf " after forward: q = %.6f; after reverse: q = %.15f, p = %.2e (start q = 1, p = 0)\n" q1 q2 (negate p2)
  putStrLn " doubling map 2x mod 1: x = 0.25 and x = 0.75 both map to 0.5, so 'back' is ambiguous."

\end{code}

8. Tracking as verb, tracks as real objects
-------------------------------------------

Standard (radar / estimation): "tracking" is the process (e.g. a
Kalman filter updating a state estimate); a "track" is the data object
it produces (state history + covariance + ID). So the verb/object split
is standard terminology: TRUE. "Tracks are real objects" in a physical
sense is SPECULATIVE.

9. The dyadic map and the logistic map
--------------------------------------

Precise statement (TRUE):
- Doubling D(t) = 2t mod 1 shifts the binary expansion one place left
  (bit-shift map). Invariant density: uniform, 1 on [0,1).
- Logistic L(x) = 4x(1-x). With x = sin^2(pi t): L(x) = sin^2(2 pi t),
  so h(t) = sin^2(pi t) is a 2-to-1 SEMI-conjugacy, h . D = L . h.
  (The tent map T is topologically conjugate to L via x = sin^2(pi y/2);
  D itself is not a homeomorphic copy of L.)
- The logistic invariant density is the push-forward of the uniform one:
  rho(x) = 1 / (pi sqrt(x(1-x))), CDF F(x) = (2/pi) arcsin(sqrt x).
  The "reverse" direction is exact: F maps logistic-distributed x back
  to uniform. So "the dyadic transformation is the logistic map's
  reverse probability distribution" is TRUE in this sense: uniform =
  F(logistic), logistic = h(uniform). As a literal "reverse" (inverse
  map) it is FALSE: neither map is invertible.
- Floating point check: in Double, 2t mod 1 runs out of bits; every
  orbit hits exactly 0 within ~53 steps (the mantissa is shifted out).

\begin{code}
sec9 :: IO ()
sec9 = do
  putStrLn "\n== 9. Dyadic vs logistic =="
  let ts = [0.1, 0.123, 0.37, 0.4142 :: Double]
  mapM_ (\t -> let x = sin (pi * t) ^ (2::Int)
               in printf " t = %.4f: L(h(t)) = %.12f, h(D(t)) = %.12f\n" t (4 * x * (1 - x)) (sin (pi * (2 * t - fromIntegral (floor (2 * t) :: Int))) ^ (2::Int))) ts
  let dbl t = let y = 2 * t in y - fromIntegral (floor y :: Int)
      zeroAt t = length (takeWhile (/= 0) (take 200 (iterate dbl t)))
  mapM_ (\t -> printf " Double orbit of 2t mod 1 from %.4f reaches exactly 0 at step %d\n" t (zeroAt t)) [0.1, 0.3, 0.7071 :: Double]
  let orbit = take 200000 (iterate (\x -> 4 * x * (1 - x)) 0.2345)
      bins = 10 :: Int
      counts = foldl' (\cs x -> let b = min (bins - 1) (floor (x * fromIntegral bins)) in [ if i == b then c + 1 else c | (i, c) <- zip [0..] cs ]) (replicate bins (0 :: Int)) (take 20000 orbit)
      cdf x = 2 / pi * asin (sqrt x)
  putStrLn " logistic orbit (20000 pts) histogram vs density mass per bin:"
  mapM_ (\(i, c) -> let a = fromIntegral i / fromIntegral bins :: Double; b = a + 1 / fromIntegral bins
                    in printf "  [%.1f,%.1f): sim %.4f, theory %.4f, uniform 0.1000\n" a b (fromIntegral c / 20000 :: Double) (cdf b - cdf a)) (zip [0 :: Int ..] counts)
\end{code}

10. log2 5 ~ 2.32: base 2 to base 10
------------------------------------

log2 5 = 2.321928..., so log2 10 = 1 + log2 5 = 3.321928...: one
decimal digit carries 3.32 bits, and one power of ten spans 3.32
octaves. 10 = 2 x 5 (two hands, five fingers): arithmetic TRUE;
fingers as the origin of base 10 is a widely held anthropological
hypothesis (SPECULATIVE-plausible, not proven).

\begin{code}
sec10 :: IO ()
sec10 = do
  putStrLn "\n== 10. log2 5 =="
  printf " log2 5 = %.6f, log2 10 = %.6f, bits for a 6-digit decimal = %.2f\n" (logBase 2 5 :: Double) (logBase 2 10 :: Double) (6 * logBase 2 10 :: Double)
\end{code}

11. Just intonation as time mentation; microtonal super-resolution
------------------------------------------------------------------

Standard: a just interval p:q makes a combined waveform that repeats
exactly, with period q / f_low (SimSuite Sim 6 prints these: 3:2 on
220 Hz repeats every 9.09 ms). Small-integer ratios = short repeat
times. "JI as time mentation" (hearing ratios as rhythms of time) is
SPECULATIVE, but it rests on a real fact: pitch perception tracks
periodicity (the missing-fundamental effect).

Microtonal "super-resolution": more equal divisions of the octave get
closer to the just ratios. 53-TET matches the fifth to 0.07 cents
(TRUE; computed below). "Super-resolution" is a metaphor
(SPECULATIVE); in imaging the term means beating a sampling limit,
which tuning does not do.

\begin{code}
sec11 :: IO ()
sec11 = do
  putStrLn "\n== 11. n-TET error vs just ratios (cents) =="
  let cents r = 1200 * logBase 2 r :: Double
      err n r = let c = cents r; step = 1200 / fromIntegral n
                in c - step * fromIntegral (round (c / step) :: Int)
  mapM_ (\n -> printf " %2d-TET: 3/2 %+7.2f, 5/4 %+7.2f, 7/4 %+7.2f\n" n (err n 1.5) (err n 1.25) (err n 1.75)) [12, 19, 22, 31, 41, 53, 72 :: Int]
\end{code}

12. MP3, MP4, WAV and "stacking error"
--------------------------------------

Facts (TRUE): MP3 = MPEG-1 Audio Layer III (also MPEG-2 Audio Layer III
for low sample rates). "III" is the LAYER index (Layers I, II, III are
three coding schemes of rising complexity in one standard), not a
generation. MP4 = MPEG-4 Part 14 (ISO/IEC 14496-14), a CONTAINER
format (based on the ISO base media file format, Part 12); it can hold
AAC audio, H.264 video and more. WAV = Microsoft/IBM RIFF container,
usually holding uncompressed linear PCM.

"WAV is theoretically better but over-accurate/noisy stacking error":
- TRUE part: 16-bit PCM is a lossless copy of what was sampled; MP3
  throws away what a psychoacoustic model predicts you cannot hear.
- FALSE part: WAV is not noisier. The noise floor is set by bit depth:
  SNR = 6.02 b + 1.76 dB = 98.1 dB at 16 bits, the same whether the PCM
  sits in a WAV or not. Stacking (summing) M independently quantised
  tracks raises the noise floor by 10 log10 M dB; that is a property of
  mixing quantised signals, not of the WAV format.

\begin{code}
sec12 :: IO ()
sec12 = do
  putStrLn "\n== 12. PCM noise floor =="
  printf " 16-bit SNR = %.2f dB, 24-bit = %.2f dB; mixing 16 tracks adds %.2f dB of noise\n"
    (6.02 * 16 + 1.76 :: Double) (6.02 * 24 + 1.76 :: Double) (10 * logBase 10 16 :: Double)
\end{code}

13. The wave between the before/after split
-------------------------------------------

The precise phenomenon: a Fourier (wave) representation of a jump
overshoots by ~9% of the jump next to it, at every truncation (Gibbs
1899). Averaging the partial sums (Fejer / Cesaro) removes the
overshoot because the Fejer kernel is a positive partition of unity:
that is the standard "intermerging" fix. DyadicDie.lhs Part B gives
the time-domain version (smoothstep blend, C1). Verdict: discontinuity
problem TRUE; blend/averaging fix TRUE; "holographic" SPECULATIVE.

\begin{code}
sec13 :: IO ()
sec13 = do
  putStrLn "\n== 13. Gibbs overshoot for a +-1 square wave =="
  let partial :: Int -> Double -> Double
      partial n x = 4 / pi * sum [ sin (fromIntegral k * x) / fromIntegral k | k <- [1, 3 .. n] ]
      fejer :: Int -> Double -> Double
      fejer n x = sum [ partial m x | m <- [0 .. n] ] / fromIntegral (n + 1)  -- sigma_n: mean of S_0..S_n
      xs :: Int -> [Double]
      xs n = [ pi * fromIntegral j / (20 * fromIntegral n) | j <- [1 .. 60 :: Int] ]
  mapM_ (\n -> printf " N = %4d: max partial sum = %.4f (limit 1.1790), Fejer-averaged max = %.4f\n"
                n (maximum (map (partial n) (xs n))) (maximum (map (fejer n) (xs n)))) [11, 101, 401 :: Int]
\end{code}

Powers of 3 vs powers of 5 (feeds the Powers of Ten doc)
--------------------------------------------------------

The fifth is 3:2, so stacking fifths makes powers of 3. Powers of 5
enter through the major third 5:4 (and major sixth 5:3); the major
triad is 4:5:6. Twelve fifths overshoot seven octaves by the
Pythagorean comma; four fifths overshoot a just major third (plus two
octaves) by the syntonic comma 81/80.

\begin{code}
secCommas :: IO ()
secCommas = do
  putStrLn "\n== Commas =="
  let c r = 1200 * logBase 2 r :: Double
  printf " Pythagorean comma (3/2)^12 / 2^7 = %.4f -> %.2f cents\n" ((1.5 :: Double) ^ (12::Int) / 128) (c (1.5 ^ (12::Int) / 128))
  printf " syntonic comma 81/80 -> %.2f cents\n" (c (81 / 80))
  printf " octaves per decade = log2 10 = %.4f\n" (logBase 2 10 :: Double)

main :: IO ()
main = sequence_ [sec1, sec2, sec3, sec6, sec7, sec9, sec10, sec11, sec12, sec13, secCommas]
\end{code}

Results: actual output of `runghc LiterateMath.lhs` (GHC 9.6.6, box, 2026-11-30 ET)
-------------------------------------------------------------------------

    == 1. Real vs analytic signal, N = 64, 5 cycles ==
     cos(5t) has bins: [5,59]  (5 and 64-5 = -5: both directions)
     e^{i5t} has bins: [5]  (only +5: one direction)
     orthogonality: mean of cos*sin over the period = 0.0e0
    
    == 2. Logistic fixed points ==
     r = 2.50: x* = 0.600000, f'(x*) = -0.50, orbit after 2000 steps = 0.600000 -> converges to x*
     r = 2.90: x* = 0.655172, f'(x*) = -0.90, orbit after 2000 steps = 0.655172 -> converges to x*
     r = 3.20: x* = 0.687500, f'(x*) = -1.20, orbit after 2000 steps = 0.799455 -> does not settle on x*
    
    == 3. Two-path interference: p = |a + b|^2 with a = b e^{i phi} = 1/sqrt 2 ==
     phi = 0.00 rad: quantum p = 1.0000, classical (add probabilities) = 0.5000
     phi = 1.57 rad: quantum p = 0.5000, classical (add probabilities) = 0.5000
     phi = 3.14 rad: quantum p = 0.0000, classical (add probabilities) = 0.5000
    
    == 6. Arcs: hyperbolic (Poincare disk) vs spherical (great circle) ==
     disk distance 0 -> (0.50,0) = 1.099 (Euclidean 0.50)
     disk distance 0 -> (0.90,0) = 2.944 (Euclidean 0.90)
     disk distance 0 -> (0.99,0) = 5.293 (Euclidean 0.99)
     great circle New York -> London = 5570 km (sphere R = 6371 km)
    
    == 7. Pendulum, velocity Verlet: 10000 steps forward, flip v, 10000 back ==
     after forward: q = 0.896332; after reverse: q = 1.000000000000010, p = -3.28e-14 (start q = 1, p = 0)
     doubling map 2x mod 1: x = 0.25 and x = 0.75 both map to 0.5, so 'back' is ambiguous.
    
    == 9. Dyadic vs logistic ==
     t = 0.1000: L(h(t)) = 0.345491502813, h(D(t)) = 0.345491502813
     t = 0.1230: L(h(t)) = 0.487434952278, h(D(t)) = 0.487434952278
     t = 0.3700: L(h(t)) = 0.531395259765, h(D(t)) = 0.531395259765
     t = 0.4142: L(h(t)) = 0.263540058536, h(D(t)) = 0.263540058536
     Double orbit of 2t mod 1 from 0.1000 reaches exactly 0 at step 55
     Double orbit of 2t mod 1 from 0.3000 reaches exactly 0 at step 54
     Double orbit of 2t mod 1 from 0.7071 reaches exactly 0 at step 53
     logistic orbit (20000 pts) histogram vs density mass per bin:
      [0.0,0.1): sim 0.1989, theory 0.2048, uniform 0.1000
      [0.1,0.2): sim 0.0916, theory 0.0903, uniform 0.1000
      [0.2,0.3): sim 0.0768, theory 0.0738, uniform 0.1000
      [0.3,0.4): sim 0.0658, theory 0.0669, uniform 0.1000
      [0.4,0.5): sim 0.0622, theory 0.0641, uniform 0.1000
      [0.5,0.6): sim 0.0648, theory 0.0641, uniform 0.1000
      [0.6,0.7): sim 0.0700, theory 0.0669, uniform 0.1000
      [0.7,0.8): sim 0.0722, theory 0.0738, uniform 0.1000
      [0.8,0.9): sim 0.0914, theory 0.0903, uniform 0.1000
      [0.9,1.0): sim 0.2062, theory 0.2048, uniform 0.1000
    
    == 10. log2 5 ==
     log2 5 = 2.321928, log2 10 = 3.321928, bits for a 6-digit decimal = 19.93
    
    == 11. n-TET error vs just ratios (cents) ==
     12-TET: 3/2   +1.96, 5/4  -13.69, 7/4  -31.17
     19-TET: 3/2   +7.22, 5/4   +7.37, 7/4  +21.46
     22-TET: 3/2   -7.14, 5/4   +4.50, 7/4  -12.99
     31-TET: 3/2   +5.18, 5/4   -0.78, 7/4   +1.08
     41-TET: 3/2   -0.48, 5/4   +5.83, 7/4   +2.97
     53-TET: 3/2   +0.07, 5/4   +1.41, 7/4   -4.76
     72-TET: 3/2   +1.96, 5/4   +2.98, 7/4   +2.16
    
    == 12. PCM noise floor ==
     16-bit SNR = 98.08 dB, 24-bit = 146.24 dB; mixing 16 tracks adds 12.04 dB of noise
    
    == 13. Gibbs overshoot for a +-1 square wave ==
     N =   11: max partial sum = 1.1810 (limit 1.1790), Fejer-averaged max = 0.9327
     N =  101: max partial sum = 1.1789 (limit 1.1790), Fejer-averaged max = 0.9323
     N =  401: max partial sum = 1.1790 (limit 1.1790), Fejer-averaged max = 0.9314
    
    == Commas ==
     Pythagorean comma (3/2)^12 / 2^7 = 1.0136 -> 23.46 cents
     syntonic comma 81/80 -> 21.51 cents
     octaves per decade = log2 10 = 3.3219

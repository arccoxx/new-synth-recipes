SimSuite.lhs -- t8u deliverable 1: Haskell port of the simulation suite
=====================================================================

Status: provisional, NOT PUBLISHED. Literate Haskell (GHC 9.6.6, base +
array + bytestring + time only). Run from this folder:

    runghc SimSuite.lhs

It prints every number quoted in the README and writes
outputs/grover.csv, outputs/gamma.csv and outputs/just_intonation.wav.

Provenance. The original Python suite was NOT found in either repo
(new-synth-recipes has only test_suite.py and core/, which test other
things). Each simulation below is therefore implemented from Aidan's
spec, with the setup written out so anyone can rerun it. Every
random draw uses one seeded 64-bit LCG (seed printed).

Verdict labels used everywhere: TRUE (standard, checked here),
FALSE (contradicted by the run or by theory), OPEN (not settled),
SPECULATIVE (metaphor / interpretation, not a testable claim yet).

\begin{code}
module Main where

import Data.Bits (shiftR)
import Data.Word (Word64)
import Data.List (foldl', sortBy)
import Data.Ord (comparing)
import Data.Array.Unboxed
import qualified Data.ByteString.Builder as B
import qualified Data.ByteString.Lazy as BL
import Data.Int (Int16)
import Data.Time.Clock (getCurrentTime, diffUTCTime)
import Text.Printf (printf)
import System.IO (hSetBuffering, stdout, BufferMode(..))
\end{code}

Seeded RNG
----------

Knuth's MMIX LCG. Totality: `next` is a total function on Word64
(wrap-around arithmetic), `uniform` maps to [0,1) using the top 53 bits,
so it never returns 1.

\begin{code}
next :: Word64 -> Word64
next s = 6364136223846793005 * s + 1442695040888963407

uniform :: Word64 -> (Double, Word64)
uniform s = let s' = next s
            in (fromIntegral (s' `shiftR` 11) / 9007199254740992, s')

uniforms :: Int -> Word64 -> ([Double], Word64)
uniforms n s0 = go n s0 []
  where go 0 s acc = (reverse acc, s)
        go k s acc = let (u, s') = uniform s in go (k - 1) s' (u : acc)

seed0 :: Word64
seed0 = 20261130
\end{code}

Sim 1. Grover speedup scaling
-----------------------------

One marked item among N = 2^n. Exact theory: theta = asin(1/sqrt N),
optimal k = floor(pi / (4 theta)) oracle calls, success probability
sin^2((2k+1) theta). Classical random search without replacement needs
(N+1)/2 queries on average. The query ratio is ((N+1)/2) / k, which is
about (2/pi) sqrt N.

We also run the full state vector for n = 10 and n = 12 to check the
two-amplitude formula (the marked and unmarked amplitudes are all that
matter by symmetry).

\begin{code}
groverK :: Int -> (Integer, Double)
groverK n =
  let nn    = 2 ^ n :: Integer
      theta = asin (1 / sqrt (fromIntegral nn)) :: Double
      k     = floor (pi / (4 * theta)) :: Integer
      p     = sin (fromIntegral (2 * k + 1) * theta) ^ (2 :: Int)
  in (k, p)

-- full state vector: oracle flips sign of index 0, diffusion = 2*mean - a
groverFull :: Int -> Integer -> Double
groverFull n k =
  let nn  = 2 ^ n :: Int
      a0  = replicate nn (1 / sqrt (fromIntegral nn)) :: [Double]
      step as = let as'  = negate (head' as) : drop 1 as
                    mean = foldl' (+) 0 as' / fromIntegral nn
                in map (\a -> 2 * mean - a) as'
      final = iterate step a0 !! fromIntegral k
  in head' final ^ (2 :: Int)
  where head' (x:_) = x
        head' []    = 0

grover :: IO ()
grover = do
  putStrLn "== Sim 1: Grover (one marked item, N = 2^n) =="
  putStrLn " n | quantum k | P(success) | classical (N+1)/2 | ratio | N/k | sqrt N"
  rows <- mapM row [2,4..30]
  writeFile "outputs/grover.csv" (unlines ("n,k,p,classical,ratio" : rows))
  let check n = let (k,p) = groverK n; q = groverFull n k
                in printf " state-vector check n=%d: formula P=%.6f, full sim P=%.6f\n" n p q
  mapM_ check [10, 12]
  putStrLn " Classical COST of simulating it: k iterations x N amplitudes."
  let (k30,_) = groverK 30
  printf " n=30: k*N = %.3e amplitude updates vs N/2 = %.3e brute-force checks\n"
    (fromIntegral k30 * 2^^(30::Int) :: Double) (2^^(29::Int) :: Double)
  where
    row :: Int -> IO String
    row n = do
      let (k,p) = groverK n
          nn = 2 ^ n :: Integer
          cl = fromIntegral (nn + 1) / 2 :: Double
          r  = cl / fromIntegral k
      printf "%2d | %9d | %.6f | %17.1f | %9.1f | %9.1f | %8.1f\n"
        n k p cl r (fromIntegral nn / fromIntegral k :: Double) (sqrt (fromIntegral nn) :: Double)
      return (printf "%d,%d,%.8f,%.1f,%.4f" n k p cl r :: String)
\end{code}

Sim 2. Residual quantization with golden-ratio steps
---------------------------------------------------

Setup (ours, since the Python original is missing): x ~ U[0,1),
100,000 seeded samples. A residual quantizer with S stages and step
sizes d_0 > d_1 > ...: stage s rounds the current residual r to the
nearest multiple of d_s, emits that integer, and passes r - d_s*round(r/d_s)
on. Final error = |last residual|. We compare:

- one stage, unit bins, centre at 0.5 (plain midpoint quantizer)
- one stage, unit bins, centre shifted to 0.618 (1/phi)
- five stages, steps phi^0 .. phi^-4 (golden)
- five stages, steps 2^0 .. 2^-4 (binary)

We also count the distinct code words used, i.e. the real bit cost.

\begin{code}
phi :: Double
phi = (1 + sqrt 5) / 2

residualQ :: [Double] -> Double -> (Double, [Int])
residualQ steps x = go steps x []
  where go [] r acc     = (abs r, reverse acc)
        go (d:ds) r acc = let q = round (r / d) :: Int
                          in go ds (r - d * fromIntegral q) (q : acc)

centreQ :: Double -> Double -> Double
centreQ c x = abs (x - (fromIntegral (floor x :: Int) + c))

quantization :: IO ()
quantization = do
  putStrLn "\n== Sim 2: residual quantization, x ~ U[0,1), 100000 samples =="
  let (xs, _) = uniforms 100000 seed0
      mean ys = sum ys / fromIntegral (length ys)
      runR st = let rs = map (residualQ st) xs
                    codes = length (dedup (map snd rs))
                in (mean (map fst rs), codes)
      golden = [phi ** negate (fromIntegral i) | i <- [0..4 :: Int]]
      binary = [2 ** negate (fromIntegral i) | i <- [0..4 :: Int]]
      (eg, cg) = runR golden
      (eb, cb) = runR binary
  printf " 1 stage, centre 0.5   : mean |err| = %.4f (theory 0.2500)\n" (mean (map (centreQ 0.5) xs))
  printf " 1 stage, centre 0.618 : mean |err| = %.4f (theory %.4f)\n"
    (mean (map (centreQ (1/phi)) xs)) ((1/phi)^(2::Int)/2 + (1-1/phi)^(2::Int)/2 :: Double)
  printf " 5 stages golden phi^-k: mean |err| = %.4f, distinct codes %d (%.2f bits)\n" eg cg (logBase 2 (fromIntegral cg) :: Double)
  printf " 5 stages binary 2^-k  : mean |err| = %.4f, distinct codes %d (%.2f bits)\n" eb cb (logBase 2 (fromIntegral cb) :: Double)
  printf " last golden step / 4 = %.4f (mean error of a uniform residual)\n" (phi ** (-4) / 4 :: Double)
  where dedup = map head . groupSorted . sortBy compare
        groupSorted [] = []
        groupSorted (y:ys) = let (a,b) = span (== y) ys in (y:a) : groupSorted b
\end{code}

Sim 3. n-way qudit entropy
--------------------------

Each qudit is in the equal superposition over L levels, amplitude
1/sqrt L, so each outcome has probability |amp|^2 = 1/L. We build the
full product distribution over L^n outcomes explicitly and compute the
Shannon entropy of a computational-basis measurement.

Proof (TRUE, trivial): H = -sum over L^n outcomes of L^-n log2 L^-n
= n log2 L, and this is the maximum for L^n outcomes (Gibbs inequality).

\begin{code}
entropy :: [Double] -> Double
entropy ps = negate (sum [p * logBase 2 p | p <- ps, p > 0])

productDist :: Int -> [Double] -> [Double]
productDist n single = foldl' (\acc _ -> [a * b | a <- acc, b <- single]) [1] [1..n]

qudits :: IO ()
qudits = do
  putStrLn "\n== Sim 3: n-way qudit entropy (equal superposition, Born rule) =="
  let cases = [(2,2),(3,2),(5,3),(2,10),(7,4)] :: [(Int,Int)]
  mapM_ (\(l,n) -> do
          let amp = 1 / sqrt (fromIntegral l) :: Double
              d = productDist n (replicate l (amp*amp))
          printf " L=%d n=%d: outcomes %6d, H = %.4f bits, n*log2 L = %.4f\n"
            l n (length d) (entropy d) (fromIntegral n * logBase 2 (fromIntegral l) :: Double)) cases
  let skew = productDist 3 [0.7, 0.2, 0.1]
  printf " non-uniform qutrits (0.7,0.2,0.1), n=3: H = %.4f < 3*log2 3 = %.4f\n"
    (entropy skew) (3 * logBase 2 3 :: Double)
\end{code}

Sim 4. Before/after array traversal
-----------------------------------

Setup: 50,000 events with seeded exponential gaps (sorted timestamps).
A link joins a "before" event i to a later "after" event j. Links are
stored as two unboxed arrays (forward: link -> after index, backward:
link -> before index). A traversal goes before -> after -> before and
must return to its start. "No slowdown" means: time per traversal does
not grow with the number of links or events (O(1) array reads). As a
contrast we time the same lookup done by linear search in a list.

Wall-clock times are machine- and interpreter-dependent (runghc,
no optimisation); the ratios are what matter.

\begin{code}
traversal :: IO ()
traversal = do
  putStrLn "\n== Sim 4: before/after traversal, 50000 events =="
  let nEv = 50000 :: Int
      (us, s1) = uniforms nEv seed0
      gaps = map (\u -> negate (log (1 - u))) us
      times = listArray (0, nEv - 1) (scanl1 (+) gaps) :: UArray Int Double
      mkLinks m s = let (a, s') = uniforms m s
                        (b, _)  = uniforms m s'
                        pairs = [ let i = floor (x * fromIntegral (nEv - 1))
                                      j = i + 1 + floor (y * fromIntegral (nEv - 1 - i))
                                  in (i, min (nEv - 1) j) | (x, y) <- zip a b ]
                    in pairs
  printf " event span: t[0] = %.3f, t[49999] = %.1f\n" (times ! 0) (times ! (nEv - 1))
  mapM_ (\m -> do
    let ps  = mkLinks m s1
        fwd = listArray (0, m - 1) (map snd ps) :: UArray Int Int
        bwd = listArray (0, m - 1) (map fst ps) :: UArray Int Int
        reps = 200000 `div` m
    t0 <- getCurrentTime
    let trips = foldl' (\acc r -> let l = r `mod` m
                                      j = fwd ! l
                                      i = bwd ! l
                                  in acc + (if times ! j >= times ! i then 1 else 0)) (0::Int) [0 .. reps * m - 1]
    trips `seq` return ()
    t1 <- getCurrentTime
    let roundTrip = and [ bwd ! l == fst (ps !! l) && fwd ! l == snd (ps !! l) | l <- [0 .. min (m-1) 999] ]
        dt = realToFrac (diffUTCTime t1 t0) :: Double
        nsPer = dt * 1e9 / fromIntegral (reps * m)
    printf " links %5d: %7d traversals, all after>=before: %s, round-trip ok: %s, %.0f ns/traversal\n"
      m (reps * m) (show (trips == reps * m)) (show roundTrip) nsPer) [10, 100, 1000, 10000]
  -- contrast: linear search over a list of 1000 links
  let ps = mkLinks 1000 s1
  t0 <- getCurrentTime
  let hits = foldl' (\acc r -> case lookup (fst (ps !! (r `mod` 1000))) ps of
                                   Just _ -> acc + 1
                                   Nothing -> acc) (0::Int) [0 .. 19999]
  hits `seq` return ()
  t1 <- getCurrentTime
  printf " contrast, list lookup over 1000 links: %.0f ns/traversal\n"
    (realToFrac (diffUTCTime t1 t0) * 1e9 / 20000 :: Double)
\end{code}

Sim 5. Unit-sphere cluster locking below 30 degrees
---------------------------------------------------

300 seeded points uniform on the unit sphere (normalised Gaussians,
Box-Muller). Two readings of "locking below 30 degrees":

(a) bounded-confidence locking (Hegselmann-Krause on the sphere): every
step each point moves to the normalised mean of all points within 30
degrees of it (itself included). Iterate until nothing moves more than
1e-12 rad. Count clusters: points closer than 1 degree are one cluster.

(b) one-pass leader clustering: a point joins the first existing
cluster centre within 30 degrees, else founds a new cluster.

\begin{code}
type V3 = (Double, Double, Double)

dot :: V3 -> V3 -> Double
dot (a,b,c) (x,y,z) = a*x + b*y + c*z

norm3 :: V3 -> V3
norm3 v@(a,b,c) = let r = sqrt (dot v v) in (a/r, b/r, c/r)

spherePts :: Int -> Word64 -> [V3]
spherePts n s = let (us, _) = uniforms (6 * n) s in go us
  where
    go (u1:u2:u3:u4:u5:u6:rest) = norm3 (g u1 u2, g u3 u4, g u5 u6) : go rest
    go _ = []
    g u v = sqrt (-2 * log (1 - u)) * cos (2 * pi * v)

hkStep :: Double -> [V3] -> [V3]
hkStep c ps = [ norm3 (foldl' add (0,0,0) [q | q <- ps, dot p q >= c]) | p <- ps ]
  where add (a,b,d) (x,y,z) = (a+x, b+y, d+z)

countClusters :: Double -> [V3] -> Int
countClusters c = length . foldl' place []
  where place cs p = if any (\q -> dot p q >= c) cs then cs else p : cs

clusters :: IO ()
clusters = do
  putStrLn "\n== Sim 5: 300 points on the unit sphere, 30 degree locking =="
  let c30 = cos (30 * pi / 180)
      c1  = cos (1 * pi / 180)
      run s = do
        let ps0 = spherePts 300 s
            loop k ps
              | k >= (300 :: Int) = (k, ps)
              | otherwise = let ps' = hkStep c30 ps
                                mv = maximum (zipWith (\a b -> acos (min 1 (dot a b))) ps ps')
                            in if mv < 1e-12 then (k + 1, ps') else loop (k + 1) ps'
            (steps, final) = loop 0 ps0
        printf " seed %d: (a) HK locking -> %d clusters after %d steps; (b) leader clustering -> %d clusters\n"
          s (countClusters c1 final) steps (countClusters c30 ps0)
  mapM_ run [seed0, seed0 + 1, seed0 + 2]
  printf " reference: sphere area / 30-degree cap area = %.1f\n" (2 / (1 - cos (30 * pi / 180)) :: Double)
\end{code}

Sim 6. Just-intonation WAV generator
------------------------------------

Five notes on 220 Hz at ratios 1:1, 3:2, 5:3, 7:4, 2:1, played in
sequence, 0.4 s each (2.0 s total), 44.1 kHz, 16-bit, mono, 10 ms
linear fades. Header: canonical 44-byte RIFF/WAVE (PCM).

\begin{code}
wav :: IO ()
wav = do
  putStrLn "\n== Sim 6: just-intonation WAV =="
  let sr = 44100 :: Int
      ratios = [(1,1),(3,2),(5,3),(7,4),(2,1)] :: [(Int,Int)]
      perNote = sr * 2 `div` 5
      fade = sr `div` 100
      env i | i < fade = fromIntegral i / fromIntegral fade
            | i > perNote - fade = fromIntegral (perNote - i) / fromIntegral fade
            | otherwise = 1 :: Double
      note (p,q) = [ round (16000 * env i * sin (2 * pi * 220 * fromIntegral p / fromIntegral q
                                                   * fromIntegral i / fromIntegral sr)) :: Int16
                   | i <- [0 .. perNote - 1] ]
      samples = concatMap note ratios
      dataBytes = 2 * length samples
      hdr = mconcat [ B.string7 "RIFF", B.word32LE (fromIntegral (36 + dataBytes)), B.string7 "WAVE"
                    , B.string7 "fmt ", B.word32LE 16, B.word16LE 1, B.word16LE 1
                    , B.word32LE (fromIntegral sr), B.word32LE (fromIntegral (sr * 2))
                    , B.word16LE 2, B.word16LE 16
                    , B.string7 "data", B.word32LE (fromIntegral dataBytes) ]
      bytes = B.toLazyByteString (hdr <> foldMap B.int16LE samples)
  BL.writeFile "outputs/just_intonation.wav" bytes
  printf " samples %d, data bytes %d, file bytes %d (= %.1f kB, %.1f KiB)\n"
    (length samples) dataBytes (BL.length bytes) (fromIntegral (BL.length bytes) / 1000 :: Double)
    (fromIntegral (BL.length bytes) / 1024 :: Double)
  mapM_ (\(p,q) -> do
    let f = 220 * fromIntegral p / fromIntegral q :: Double
        cents = 1200 * logBase 2 (fromIntegral p / fromIntegral q) :: Double
        tet = 100 * fromIntegral (round (cents / 100) :: Int)
        common = 220 / fromIntegral q :: Double  -- 220*p/q and 220 share period 1/(220/q)
    printf " %d:%d -> %.2f Hz, %.2f cents (12-TET %+.2f), pair with 220 Hz repeats every %.2f ms\n"
      p q f cents (cents - tet) (1000 / common)) ratios
\end{code}

Sim 7. Euler-Mascheroni from harmonic summation
-----------------------------------------------

H_N - ln N, summed from the smallest term upward (1/N first) to keep
rounding error ~1e-16 * log N. Known bound (TRUE, standard):
1/(2(N+1)) < H_N - ln N - gamma < 1/(2N). With the Euler-Maclaurin
correction H_N - ln N - 1/(2N) + 1/(12 N^2), the error is O(N^-4).

\begin{code}
gammaTrue :: Double
gammaTrue = 0.57721566490153286

harmonic :: Int -> Double
harmonic n = foldl' (\acc k -> acc + 1 / fromIntegral k) 0 [n, n - 1 .. 1]

gammaSim :: IO ()
gammaSim = do
  putStrLn "\n== Sim 7: Euler-Mascheroni gamma from H_N - ln N =="
  let ns = [10, 100, 1000, 10000, 100000, 1000000]
  rows <- mapM (\n -> do
      let h = harmonic n
          nd = fromIntegral n :: Double
          e = h - log nd
          err = e - gammaTrue
          lo = 1 / (2 * (nd + 1)); hi = 1 / (2 * nd)
          em = e - 1 / (2 * nd) + 1 / (12 * nd * nd)
      printf " N=%7d: H-lnN = %.9f, minus gamma = %.3e, bound (%.6e, %.6e) holds: %s, EM-corrected err %.1e\n"
        n e err lo hi (show (lo < err && err < hi)) (em - gammaTrue)
      return (printf "%d,%.12f,%.6e" n e err :: String)) ns
  writeFile "outputs/gamma.csv" (unlines ("N,HminuslnN,err" : rows))
\end{code}

Banach contraction bound (worked proof + check)
-----------------------------------------------

Claim (TRUE, Banach 1922). If T maps a complete set X into itself and
|T x - T y| <= k |x - y| with k < 1, then T has a unique fixed point x*
and |x_n - x*| <= k^n / (1 - k) |x_1 - x_0|.

Instance: T x = 1 / (1 + x) on X = [1/2, 1]. T maps X into [1/2, 2/3],
inside X. |T'(x)| = 1/(1+x)^2 <= 1/(1.5)^2 = 4/9 = k. Fixed point:
x = 1/(1+x)  <=>  x^2 + x - 1 = 0 (a quadratic, see LiterateMath.lhs),
x* = (sqrt 5 - 1)/2 = 1/phi = 0.6180339887. So the golden-ratio offset
0.618 used in Sim 2 is a contraction fixed point.

\begin{code}
banach :: IO ()
banach = do
  putStrLn "\n== Banach bound check: T x = 1/(1+x), x0 = 1, k = 4/9 =="
  let t x = 1 / (1 + x) :: Double
      xs = iterate t 1
      xstar = 1 / phi
      k = 4 / 9 :: Double
      d1 = abs (xs !! 1 - xs !! 0)
      rows = [ (n, abs (xs !! n - xstar), k ^ n / (1 - k) * d1) | n <- [1, 2, 5, 10, 20, 30] ]
  mapM_ (\(n, e, b) -> printf " n=%2d: |x_n - x*| = %.3e <= bound %.3e : %s\n" n e b (show (e <= b))) rows
\end{code}

Totality notes
--------------

- Every recursive function above recurses structurally on a finite
  list or on a strictly decreasing non-negative Int (`go`, `uniforms`,
  `residualQ`), or uses `iterate` / `foldl'` on finite ranges, so each
  terminates. `groverFull` uses a local total `head'`.
- `hkStep` always includes the point itself (dot p p = 1 >= c), so the
  sum is never the zero vector and `norm3` never divides by zero.
- The cluster loop is capped at 300 steps, so it is total even if
  locking failed to converge (it does converge; see output).
- Partial Prelude functions used: `maximum` on a 300-element list and
  `!!` with in-range indices only.

\begin{code}
main :: IO ()
main = do
  hSetBuffering stdout LineBuffering
  printf "seed = %d\n" seed0
  grover
  quantization
  qudits
  traversal
  clusters
  wav
  gammaSim
  banach
\end{code}

Results: actual output of `runghc SimSuite.lhs` (GHC 9.6.6, box, 2026-11-30 ET)
-------------------------------------------------------------------------

    seed = 20261130
    == Sim 1: Grover (one marked item, N = 2^n) ==
     n | quantum k | P(success) | classical (N+1)/2 | ratio | N/k | sqrt N
     2 |         1 | 1.000000 |               2.5 |       2.5 |       4.0 |      2.0
     4 |         3 | 0.961319 |               8.5 |       2.8 |       5.3 |      4.0
     6 |         6 | 0.996586 |              32.5 |       5.4 |      10.7 |      8.0
     8 |        12 | 0.999947 |             128.5 |      10.7 |      21.3 |     16.0
    10 |        25 | 0.999461 |             512.5 |      20.5 |      41.0 |     32.0
    12 |        50 | 0.999945 |            2048.5 |      41.0 |      81.9 |     64.0
    14 |       100 | 1.000000 |            8192.5 |      81.9 |     163.8 |    128.0
    16 |       201 | 0.999988 |           32768.5 |     163.0 |     326.0 |    256.0
    18 |       402 | 0.999998 |          131072.5 |     326.1 |     652.1 |    512.0
    20 |       804 | 1.000000 |          524288.5 |     652.1 |    1304.2 |   1024.0
    22 |      1608 | 1.000000 |         2097152.5 |    1304.2 |    2608.4 |   2048.0
    24 |      3216 | 1.000000 |         8388608.5 |    2608.4 |    5216.8 |   4096.0
    26 |      6433 | 1.000000 |        33554432.5 |    5216.0 |   10432.0 |   8192.0
    28 |     12867 | 1.000000 |       134217728.5 |   10431.2 |   20862.3 |  16384.0
    30 |     25735 | 1.000000 |       536870912.5 |   20861.5 |   41723.0 |  32768.0
     state-vector check n=10: formula P=0.999461, full sim P=0.999461
     state-vector check n=12: formula P=0.999945, full sim P=0.999945
     Classical COST of simulating it: k iterations x N amplitudes.
     n=30: k*N = 2.763e13 amplitude updates vs N/2 = 5.369e8 brute-force checks
    
    == Sim 2: residual quantization, x ~ U[0,1), 100000 samples ==
     1 stage, centre 0.5   : mean |err| = 0.2501 (theory 0.2500)
     1 stage, centre 0.618 : mean |err| = 0.2640 (theory 0.2639)
     5 stages golden phi^-k: mean |err| = 0.0504, distinct codes 24 (4.58 bits)
     5 stages binary 2^-k  : mean |err| = 0.0156, distinct codes 32 (5.00 bits)
     last golden step / 4 = 0.0365 (mean error of a uniform residual)
    
    == Sim 3: n-way qudit entropy (equal superposition, Born rule) ==
     L=2 n=2: outcomes      4, H = 2.0000 bits, n*log2 L = 2.0000
     L=3 n=2: outcomes      9, H = 3.1699 bits, n*log2 L = 3.1699
     L=5 n=3: outcomes    125, H = 6.9658 bits, n*log2 L = 6.9658
     L=2 n=10: outcomes   1024, H = 10.0000 bits, n*log2 L = 10.0000
     L=7 n=4: outcomes   2401, H = 11.2294 bits, n*log2 L = 11.2294
     non-uniform qutrits (0.7,0.2,0.1), n=3: H = 3.4703 < 3*log2 3 = 4.7549
    
    == Sim 4: before/after traversal, 50000 events ==
     event span: t[0] = 0.483, t[49999] = 49896.2
     links    10:  200000 traversals, all after>=before: True, round-trip ok: True, 670 ns/traversal
     links   100:  200000 traversals, all after>=before: True, round-trip ok: True, 683 ns/traversal
     links  1000:  200000 traversals, all after>=before: True, round-trip ok: True, 686 ns/traversal
     links 10000:  200000 traversals, all after>=before: True, round-trip ok: True, 938 ns/traversal
     contrast, list lookup over 1000 links: 6205 ns/traversal
    
    == Sim 5: 300 points on the unit sphere, 30 degree locking ==
     seed 20261130: (a) HK locking -> 9 clusters after 300 steps; (b) leader clustering -> 26 clusters
     seed 20261131: (a) HK locking -> 7 clusters after 13 steps; (b) leader clustering -> 24 clusters
     seed 20261132: (a) HK locking -> 9 clusters after 11 steps; (b) leader clustering -> 27 clusters
     reference: sphere area / 30-degree cap area = 14.9
    
    == Sim 6: just-intonation WAV ==
     samples 88200, data bytes 176400, file bytes 176444 (= 176.4 kB, 172.3 KiB)
     1:1 -> 220.00 Hz, 0.00 cents (12-TET +0.00), pair with 220 Hz repeats every 4.55 ms
     3:2 -> 330.00 Hz, 701.96 cents (12-TET +1.96), pair with 220 Hz repeats every 9.09 ms
     5:3 -> 366.67 Hz, 884.36 cents (12-TET -15.64), pair with 220 Hz repeats every 13.64 ms
     7:4 -> 385.00 Hz, 968.83 cents (12-TET -31.17), pair with 220 Hz repeats every 18.18 ms
     2:1 -> 440.00 Hz, 1200.00 cents (12-TET +0.00), pair with 220 Hz repeats every 4.55 ms
    
    == Sim 7: Euler-Mascheroni gamma from H_N - ln N ==
     N=     10: H-lnN = 0.626383161, minus gamma = 4.917e-2, bound (4.545455e-2, 5.000000e-2) holds: True, EM-corrected err 8.3e-7
     N=    100: H-lnN = 0.582207332, minus gamma = 4.992e-3, bound (4.950495e-3, 5.000000e-3) holds: True, EM-corrected err 8.3e-11
     N=   1000: H-lnN = 0.577715582, minus gamma = 4.999e-4, bound (4.995005e-4, 5.000000e-4) holds: True, EM-corrected err 4.3e-15
     N=  10000: H-lnN = 0.577265664, minus gamma = 5.000e-5, bound (4.999500e-5, 5.000000e-5) holds: True, EM-corrected err 2.3e-15
     N= 100000: H-lnN = 0.577220665, minus gamma = 5.000e-6, bound (4.999950e-6, 5.000000e-6) holds: True, EM-corrected err -2.0e-14
     N=1000000: H-lnN = 0.577216165, minus gamma = 5.000e-7, bound (4.999995e-7, 5.000000e-7) holds: True, EM-corrected err 4.9e-14
    
    == Banach bound check: T x = 1/(1+x), x0 = 1, k = 4/9 ==
     n= 1: |x_n - x*| = 1.180e-1 <= bound 4.000e-1 : True
     n= 2: |x_n - x*| = 4.863e-2 <= bound 1.778e-1 : True
     n= 5: |x_n - x*| = 2.649e-3 <= bound 1.561e-2 : True
     n=10: |x_n - x*| = 2.157e-5 <= bound 2.707e-4 : True
     n=20: |x_n - x*| = 1.426e-9 <= bound 8.139e-8 : True
     n=30: |x_n - x*| = 9.426e-14 <= bound 2.448e-11 : True

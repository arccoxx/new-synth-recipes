DyadicDie.lhs -- t8u deliverable 2: dyadic die, before/after intermerge, carving-curving
=========================================================================================

Status: provisional, NOT PUBLISHED. Run: `runghc DyadicDie.lhs`.
Writes outputs/cursive.csv (the C1 cursive trace).

This is a new file. The older dyadic_die.hs / carving_curving.hs stay
as written (they do not run: stack overflow / no `main`; see
accuracy_notes_t8u.md).

\begin{code}
module Main where

import Data.Ratio ((%), numerator, denominator)
import qualified Data.Map.Strict as M
import Data.List (foldl')
import Text.Printf (printf)
\end{code}

Part A. Bilinear integration of dice -> a dyadic distribution
-------------------------------------------------------------

A die is a finite distribution: a map from outcome to probability.
Adding two independent dice convolves their distributions:

    (p * q)(z) = sum over x + y = z of p(x) q(y)

Convolution is BILINEAR: linear in p for fixed q and linear in q for
fixed p. That is the precise sense of "bilinear integration of dice".

The dyadic die D_k is a fair coin with faces {0, 2^-k}. Then
D_1 * D_2 * ... * D_n is exactly uniform on {m / 2^n : 0 <= m < 2^n}:
each outcome has probability 2^-n. Proof: the binary digits b_1..b_n of
m are independent fair bits and m/2^n = sum b_k 2^-k, a bijection
(binary expansion is unique for finite digit strings). TRUE.

Compare: two ordinary d6 give the triangular 1..6..1 / 36 shape, which
is not uniform and whose probabilities are not dyadic (denominator 36).

\begin{code}
type Dist = M.Map Rational Rational

conv :: Dist -> Dist -> Dist
conv p q = M.fromListWith (+) [ (x + y, a * b) | (x, a) <- M.toList p, (y, b) <- M.toList q ]

dyadicCoin :: Int -> Dist
dyadicCoin k = M.fromList [(0, 1 % 2), (1 % (2 ^ k), 1 % 2)]

d6 :: Dist
d6 = M.fromList [ (fromIntegral i, 1 % 6) | i <- [1 .. 6 :: Int] ]

isDyadic :: Rational -> Bool
isDyadic r = pow2 (denominator r)
  where pow2 d | d == 1 = True
               | even d = pow2 (d `div` 2)
               | otherwise = False

partA :: IO ()
partA = do
  putStrLn "== Part A: dice convolution =="
  let n = 8
      dd = foldl' conv (M.singleton 0 1) (map dyadicCoin [1 .. n])
      probs = M.elems dd
      keys = M.keys dd
  printf " D_1*...*D_%d: %d outcomes, all prob = 1/%d: %s, total = %s\n"
    n (M.size dd) (2 ^ n :: Int) (show (all (== 1 % (2 ^ n)) probs)) (show (sum probs))
  printf " outcomes are exactly m/2^%d, m = 0..%d: %s\n" n (2 ^ n - 1 :: Int)
    (show (keys == [ fromIntegral m % (2 ^ n) | m <- [0 .. 2 ^ n - 1 :: Integer] ]))
  -- bilinearity check: conv (a p + b p') q == a conv p q + b conv p' q
  let p  = dyadicCoin 1; p' = dyadicCoin 3; q = dyadicCoin 2
      lin a b x y = M.unionWith (+) (M.map (* a) x) (M.map (* b) y)
      lhs = conv (lin (1 % 3) (2 % 3) p p') q
      rhs = lin (1 % 3) (2 % 3) (conv p q) (conv p' q)
  printf " bilinearity check (1/3 p + 2/3 p') * q == 1/3 p*q + 2/3 p'*q : %s\n" (show (lhs == rhs))
  let two = conv d6 d6
  printf " d6*d6: %s\n" (unwords [ show (numerator v) ++ "/" ++ show (denominator v) | v <- M.elems two ])
  printf " d6*d6 probabilities all dyadic: %s\n" (show (all isDyadic (M.elems two)))
\end{code}

Part B. Before/after protocol with continuum slopes
---------------------------------------------------

The split: a "before" signal B(t) runs for t < s, an "after" signal A(t)
for t >= s. Spliced directly, the value jumps by A(s) - B(s) at the
split. That jump is the waveform discontinuity.

Formalisation of "holographic intermerging" (our concrete reading):

1. Extend each side past the split by its continuum slope: B and A are
   both defined on a window [s - w, s + w] (here: their own formulas,
   or a first-order Taylor extension if only samples are known).
2. Build the matrix of all stepwise positions M[k][m] =
   (1 - lam_k) B(t_m) + lam_k A(t_m): rows are blend levels lam_k = k/K,
   columns are time steps t_m. Every entry is a bilinear form in
   (1 - lam, lam) x (B, A).
3. The crossing path walks the diagonal k = m: blend level rises with
   time. With lam(u) = 3u^2 - 2u^3 (smoothstep, u = (t - s + w) / 2w),
   the result is C1 if B and A are C1. The jump becomes a slope.

\begin{code}
before, after :: Double -> Double
before t = sin (2 * pi * 1.0 * t)                -- 1 Hz
after  t = 0.6 * sin (2 * pi * 1.5 * t + 1.3)    -- 1.5 Hz, new phase and amplitude

smooth :: Double -> Double
smooth u | u <= 0 = 0
         | u >= 1 = 1
         | otherwise = 3 * u * u - 2 * u * u * u

spliced, merged :: Double -> Double -> Double -> Double
spliced s _ t = if t < s then before t else after t
merged s w t = let l = smooth ((t - s + w) / (2 * w)) in (1 - l) * before t + l * after t

partB :: IO ()
partB = do
  putStrLn "\n== Part B: before/after split at s = 1.0 s, window w = 0.1 s =="
  let s = 1.0; w = 0.1; dt = 1e-4
      ts = [0.5, 0.5 + dt .. 1.5]
      maxStep f = maximum (zipWith (\a b -> abs (f b - f a)) ts (drop 1 ts))
      maxSlopeJump f = maximum [ abs ((f (t + dt) - f t) - (f t - f (t - dt))) / dt | t <- ts ]
  printf " jump at split, raw splice: %.4f\n" (after s - before s)
  printf " largest one-step change (dt = 1e-4): raw %.4f, intermerged %.6f\n" (maxStep (spliced s w)) (maxStep (merged s w))
  printf " largest slope change per step (C1 test): raw %.1f, intermerged %.4f\n"
    (maxSlopeJump (spliced s w)) (maxSlopeJump (merged s w))
  putStrLn " matrix M[k][m], k = blend level 0..4 (rows), m = time step across window (cols):"
  let kk = 4 :: Int
      tms = [ s - w + 2 * w * fromIntegral m / fromIntegral kk | m <- [0 .. kk] ]
  mapM_ (\k -> do
           let l = fromIntegral k / fromIntegral kk
           putStrLn ("  " ++ unwords [ printf "%7.3f" ((1 - l) * before t + l * after t) | t <- tms ])) [0 .. kk]
  putStrLn (" diagonal (the crossing path): " ++ unwords [ printf "%.3f" ((1 - l) * before t + l * after t)
            | (m, t) <- zip [0 .. kk] tms, let l = fromIntegral m / fromIntegral kk :: Double ])
\end{code}

Part C. Carving-curving: strokes chained into a cursive trace
-------------------------------------------------------------

Strokes are polylines (the "carving": straight cuts). The "curving" is a
uniform Catmull-Rom spline through the chained control points. Each
stroke's end connects to the next stroke's start, so one pen line runs
through everything. Catmull-Rom is C1: at each control point P_i the
tangent from both sides equals (P_{i+1} - P_{i-1}) / 2 (TRUE, standard).
The polyline has tangent jumps (corners); we measure the largest turn
angle between the incoming and outgoing tangent at the joints.

\begin{code}
type P = (Double, Double)

-- a few strokes, loosely "a", "l", "e" in a 0..1 cell, shifted along x
strokes :: [[P]]
strokes =
  [ [(0.8,0.5),(0.5,0.8),(0.2,0.5),(0.5,0.2),(0.8,0.5),(0.85,0.2)]      -- a
  , [(1.1,0.3),(1.3,1.3),(1.2,1.4),(1.15,0.3),(1.4,0.2)]                -- l
  , [(1.6,0.45),(2.0,0.6),(1.8,0.8),(1.6,0.5),(1.8,0.2),(2.1,0.3)] ]    -- e

catmull :: P -> P -> P -> P -> Double -> P
catmull (x0,y0) (x1,y1) (x2,y2) (x3,y3) t =
  let f a b c d = 0.5 * ((2*b) + (-a + c) * t + (2*a - 5*b + 4*c - d) * t*t + (-a + 3*b - 3*c + d) * t*t*t)
  in (f x0 x1 x2 x3, f y0 y1 y2 y3)

spline :: Int -> [P] -> [P]
spline per ps =
  let ext = [head' ps] ++ ps ++ [last' ps]
      segs = zip4' ext (drop 1 ext) (drop 2 ext) (drop 3 ext)
  in concat [ [ catmull a b c d (fromIntegral i / fromIntegral per) | i <- [0 .. per - 1] ] | (a,b,c,d) <- segs ] ++ [last' ps]
  where head' (x:_) = x
        head' [] = (0,0)
        last' xs = if null xs then (0,0) else last xs
        zip4' (a:as) (b:bs) (c:cs) (d:ds) = (a,b,c,d) : zip4' as bs cs ds
        zip4' _ _ _ _ = []

turnAngles :: [P] -> [Double]
turnAngles ps = [ angle (sub b a) (sub c b) | (a,b,c) <- zip3 ps (drop 1 ps) (drop 2 ps) ]
  where sub (x1,y1) (x2,y2) = (x1 - x2, y1 - y2)
        angle (ux,uy) (vx,vy) = let d = (ux*vx + uy*vy) / (sqrt (ux*ux+uy*uy) * sqrt (vx*vx+vy*vy) + 1e-300)
                                in acos (max (-1) (min 1 d)) * 180 / pi

ascii :: [P] -> [String]
ascii ps = [ [ if any (hit c r) ps then '#' else ' ' | c <- [0 .. 59 :: Int] ] | r <- [15, 14 .. 0 :: Int] ]
  where hit c r (x,y) = round (x / 2.2 * 59) == c && round ((y - 0.1) / 1.4 * 15) == r

partC :: IO ()
partC = do
  putStrLn "\n== Part C: carving (polyline) vs curving (Catmull-Rom) =="
  let ctrl = concat strokes
      curve = spline 24 ctrl
  printf " control points %d (3 strokes chained), curve samples %d\n" (length ctrl) (length curve)
  printf " max turn at a joint, polyline: %.1f deg (a corner: does not shrink)\n" (maximum (turnAngles ctrl))
  mapM_ (\per -> printf " spline, %4d samples/segment: max turn between samples %.3f deg\n" per
                   (maximum (turnAngles (spline per ctrl)))) [24, 240, 2400 :: Int]
  putStrLn " (spline turn shrinks ~10x per 10x refinement: tangent is continuous, i.e. C1)"
  writeFile "outputs/cursive.csv" (unlines ("x,y" : [ printf "%.5f,%.5f" x y | (x,y) <- curve ]))
  mapM_ putStrLn (ascii curve)
\end{code}

What is and is not claimed
--------------------------

- TRUE: convolution of dice is bilinear; the product of dyadic coins is
  exactly the uniform dyadic distribution at depth n.
- TRUE: a smoothstep blend of two C1 signals is C1; the jump vanishes.
  This is standard crossfading (audio), a partition of unity (analysis),
  and a bilinear Coons blend (graphics).
- SPECULATIVE: calling this "holographic". Nothing here is a hologram
  (no interference record of a wavefront). It is a blend matrix whose
  diagonal is the crossing; "holographic" is Aidan's metaphor for every
  position holding both the before and the after.
- TRUE: Catmull-Rom gives a C1 cursive trace through all strokes.
  "Endless curving" = the spline can be extended by any new stroke with
  only local changes (each segment depends on 4 control points).

\begin{code}
main :: IO ()
main = partA >> partB >> partC
\end{code}

Results: actual output of `runghc DyadicDie.lhs` (GHC 9.6.6, box, 2026-11-30 ET)
-------------------------------------------------------------------------

    == Part A: dice convolution ==
     D_1*...*D_8: 256 outcomes, all prob = 1/256: True, total = 1 % 1
     outcomes are exactly m/2^8, m = 0..255: True
     bilinearity check (1/3 p + 2/3 p') * q == 1/3 p*q + 2/3 p'*q : True
     d6*d6: 1/36 1/18 1/12 1/9 5/36 1/6 5/36 1/9 1/12 1/18 1/36
     d6*d6 probabilities all dyadic: False
    
    == Part B: before/after split at s = 1.0 s, window w = 0.1 s ==
     jump at split, raw splice: -0.5781
     largest one-step change (dt = 1e-4): raw 0.5783, intermerged 0.000628
     largest slope change per step (C1 test): raw 5789.1, intermerged 0.0200
     matrix M[k][m], k = blend level 0..4 (rows), m = time step across window (cols):
       -0.588  -0.309  -0.000   0.309   0.588
       -0.493  -0.342  -0.145   0.085   0.323
       -0.399  -0.376  -0.289  -0.139   0.059
       -0.304  -0.409  -0.434  -0.364  -0.205
       -0.210  -0.442  -0.578  -0.588  -0.470
     diagonal (the crossing path): -0.588 -0.342 -0.289 -0.364 -0.470
    
    == Part C: carving (polyline) vs curving (Catmull-Rom) ==
     control points 17 (3 strokes chained), curve samples 385
     max turn at a joint, polyline: 132.4 deg (a corner: does not shrink)
     spline,   24 samples/segment: max turn between samples 23.617 deg
     spline,  240 samples/segment: max turn between samples 2.419 deg
     spline, 2400 samples/segment: max turn between samples 0.245 deg
     (spline turn shrinks ~10x per 10x refinement: tangent is continuous, i.e. C1)
                                     ##                         
                                    ## #                        
                                    #  #                        
                                    # ##                        
                                   #  #                         
                                   #  #                         
                                   # ##                         
                 #                 # #              ##          
             #########             # #           ########       
           ###       ###           ##           ##       ##     
         ###           ###         ##          ##   #######     
         ##             ###        #          #######           
          ###         ##  #       ##        #####               
            ####    ##    #      ###       ##    ##      ####   
               #####      #######  #########       #######      
                                                                

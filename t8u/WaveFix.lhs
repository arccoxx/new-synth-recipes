WaveFix.lhs -- t8u deliverable 3: continuous non-integer quantization, twice-generative lookup, CFL
====================================================================================================

Status: provisional, NOT PUBLISHED. Run: `runghc WaveFix.lhs`.
New file; the older wave_discontinuity_fix.hs needs the `vector`
package, which is not installed, so it does not run here (logged).

\begin{code}
module Main where

import Data.Array
import Data.List (foldl')
import Text.Printf (printf)
\end{code}

Part A. Continuous-to-continuous, non-integer quantization
----------------------------------------------------------

Step size d is any positive real (here d = 1/phi = 0.618..., so
[0, 1) holds 1.618 cells: a non-integer bin count). Hard quantization
q(x) = d * round(x / d) is a discontinuous staircase. The soft map

    S(x) = x - (a d / 2 pi) sin(2 pi x / d),   0 <= a <= 1

is continuous (smooth, in fact) and monotone (S'(x) = 1 - a cos(2 pi x/d) >= 0).
Its fixed points are the lattice points n d ("units on the axis") and
the cell centres (n + 1/2) d ("quanta between the cells"):

- at n d:        S' = 1 - a      -> attracting for 0 < a <= 1 (superattracting at a = 1)
- at (n+1/2) d:  S' = 1 + a > 1  -> repelling

So iterating S flows every point continuously to its nearest unit, and
the cell centres are the watersheds between cells. Each single
application of S is a continuous map of the continuum into itself: the
quantization happens inside the manifold, as a flow, not as a jump.

Contraction bound (proof): with a = 1, on |x - n d| <= d/8,
|S'(x)| = 1 - cos(2 pi e / d) <= 1 - cos(pi/4) = 0.2929 = k, and S maps
that interval into itself, so Banach gives |S^m x - n d| <= k^m (d/8).
(The true rate is faster: S(x) - nd = O(e^3).)

\begin{code}
phi :: Double
phi = (1 + sqrt 5) / 2

softQ :: Double -> Double -> Double -> Double
softQ a d x = x - a * d / (2 * pi) * sin (2 * pi * x / d)

hardQ :: Double -> Double -> Double
hardQ d x = d * fromIntegral (round (x / d) :: Int)

partA :: IO ()
partA = do
  putStrLn "== Part A: soft quantizer, d = 1/phi, a = 1 =="
  let d = 1 / phi
      xs = [0, 0.001 .. 3]
      iterS m x = iterate (softQ 1 d) x !! m
      maxErr m = maximum [ abs (iterS m x - hardQ d x) | x <- xs, abs (x / d - fromIntegral (round (x / d) :: Int)) < 0.45 ]
      maxJump f = maximum (zipWith (\u v -> abs (f v - f u)) xs (drop 1 xs))
  printf " cells in [0,1): %.4f (non-integer)\n" (1 / d)
  printf " largest jump between neighbouring inputs (dx=0.001): hard %.4f, soft S %.5f\n" (maxJump (hardQ d)) (maxJump (softQ 1 d))
  mapM_ (\m -> printf " after %d applications of S: max |S^m x - nearest unit| = %.2e (x within 0.45 cell of a unit)\n" m (maxErr m)) [1, 2, 3, 5 :: Int]
  let e0 = d / 8; k = 1 - cos (pi / 4)
  mapM_ (\m -> let x = d * 3 + e0; e = abs (iterS m x - 3 * d)
               in printf " Banach check m=%d: |S^m x - 3d| = %.2e <= k^m d/8 = %.2e : %s\n" m e (k ^ m * e0) (show (e <= k ^ m * e0))) [1, 2, 3 :: Int]
  printf " cell centre 0.5d is a fixed point: S(0.5d) - 0.5d = %.1e; nudged by 1e-6 it leaves: %.2e after 5 steps\n"
    (softQ 1 d (0.5 * d) - 0.5 * d) (iterS 5 (0.5 * d + 1e-6) - 0.5 * d)
\end{code}

The matrix band: units on the axis, quanta between the cells
-------------------------------------------------------------

Take a 2-D (time x frequency) grid of square cells of side d. A rising
chirp f(t) = 0.3 + 0.8 t passes through a band of cells around the
diagonal. Marking which cells it visits (#) and where the soft flow
sends each sample (the unit it locks to, o) shows quanta living inside
cells and units living on the grid lines.

\begin{code}
band :: IO ()
band = do
  putStrLn "\n== Band: chirp f(t) = 0.3 + 0.8 t on a grid of d x d cells, d = 0.25 =="
  let d = 0.25
      ts = [0, 0.01 .. 2]
      cellOf v = floor (v / d) :: Int
      visited = [ (cellOf t, cellOf (0.3 + 0.8 * t)) | t <- ts ]
      units = [ (round (t / d) :: Int, round (iterate (softQ 1 d) (0.3 + 0.8 * t) !! 6 / d) :: Int) | t <- ts ]
  mapM_ (\r -> putStrLn ("  " ++ concat [ if (c, r) `elem` visited then "#" else if (c, r) `elem` units then "o" else "." | c <- [0 .. 7] ]))
        [7, 6 .. 0]
  printf " cells visited: %d of 64 (a band, not the whole matrix)\n" (length (dedup visited))
  where dedup = foldl' (\acc x -> if x `elem` acc then acc else x : acc) []
\end{code}

Part B. The twice-generative system: secondary precomputed in the primary
-------------------------------------------------------------------------

Primary: the sequence H_n (harmonic numbers). Secondary: the running
gamma estimate g_n = H_n - ln n - 1/(2n). Instead of recomputing the
secondary by summing n terms each time it is asked for (O(n) per
query), the primary table stores (H_n, g_n) together, built once by
a lazy self-referential array (each cell reads the previous cell).
A query at time n is then one array read: O(1). This is ordinary
memoisation / dynamic programming, TRUE and standard.

\begin{code}
table :: Int -> Array Int (Double, Double)
table n = t
  where t = listArray (1, n) [ cell k | k <- [1 .. n] ]
        cell 1 = (1, 1 - 0.5)
        cell k = let h = fst (t ! (k - 1)) + 1 / fromIntegral k
                 in (h, h - log (fromIntegral k) - 1 / (2 * fromIntegral k))

secondaryByIteration :: Int -> Double
secondaryByIteration k = let h = foldl' (\a j -> a + 1 / fromIntegral j) 0 [1 .. k]
                         in h - log (fromIntegral k) - 1 / (2 * fromIntegral k)

partB :: IO ()
partB = do
  putStrLn "\n== Part B: twice-generative table (H_n, gamma_n), n <= 100000 =="
  let t = table 100000
      qs = [10, 1000, 99999, 100000]
  mapM_ (\k -> printf " lookup t!%d = (H = %.9f, secondary = %.12f); recomputed by %d-term sum: %.12f, equal to 1e-12: %s\n"
                  k (fst (t ! k)) (snd (t ! k)) k (secondaryByIteration k) (show (abs (snd (t ! k) - secondaryByIteration k) < 1e-12))) qs
  putStrLn " cost: build once O(n); each later time lookup O(1); iteration costs O(n) per query."
\end{code}

Part C. CFL: the discrete grid breaking the continuum speed limit
-----------------------------------------------------------------

Advection u_t + c u_x = 0 (exact solution: the initial bump moves at
speed c, unchanged). First-order upwind scheme on a periodic grid:
u_j <- u_j - C (u_j - u_{j-1}), Courant number C = c dt / dx.

Von Neumann (proof): a Fourier mode e^{i k j dx} is multiplied by
g = 1 - C (1 - e^{-i k dx}); |g|^2 = 1 - 2 C (1 - C)(1 - cos k dx).
So |g| <= 1 for every k iff 0 <= C <= 1 (TRUE, Courant-Friedrichs-Lewy
1928). For C > 1 the information in the continuum travels farther in
one step (c dt) than the stencil can reach (dx): the numerical domain
of dependence no longer contains the physical one, and the scheme
blows up. That is the precise sense of "the grid violating the
continuum's speed limit".

\begin{code}
upwind :: Double -> Int -> [Double] -> [Double]
upwind cfl steps u0 = iterate step u0 !! steps
  where step u = zipWith (\a b -> a - cfl * (a - b)) u (last u : init u)

partC :: IO ()
partC = do
  putStrLn "\n== Part C: CFL, 200 cells, smooth bump, 200 steps =="
  let n = 200 :: Int
      u0 = [ exp (negate (((fromIntegral j - 50) / 6) ^ (2 :: Int))) | j <- [0 .. n - 1] ] :: [Double]
  mapM_ (\c -> do
    let u = upwind c 200 u0
        gmax = maximum [ sqrt (1 - 2 * c * (1 - c) * (1 - cos k)) | k <- [0, 0.01 .. pi] ]
    printf " C = %.2f: max |u| after 200 steps = %.3e (start 1.000), max |g| = %.4f -> %s\n"
      c (maximum (map abs u)) gmax (if gmax <= 1 + 1e-12 then "stable" else "UNSTABLE" :: String)) [0.5, 0.9, 1.0, 1.05, 1.5 :: Double]
  putStrLn " C = 1.00 is the exact shift (each step moves the bump one cell, no smearing)."

main :: IO ()
main = partA >> band >> partB >> partC
\end{code}

Results: actual output of `runghc WaveFix.lhs` (GHC 9.6.6, box, 2026-11-30 ET)
-------------------------------------------------------------------------

    == Part A: soft quantizer, d = 1/phi, a = 1 ==
     cells in [0,1): 1.6180 (non-integer)
     largest jump between neighbouring inputs (dx=0.001): hard 0.6180, soft S 0.00200
     after 1 applications of S: max |S^m x - nearest unit| = 2.48e-1 (x within 0.45 cell of a unit)
     after 2 applications of S: max |S^m x - nearest unit| = 1.90e-1 (x within 0.45 cell of a unit)
     after 3 applications of S: max |S^m x - nearest unit| = 9.83e-2 (x within 0.45 cell of a unit)
     after 5 applications of S: max |S^m x - nearest unit| = 6.50e-5 (x within 0.45 cell of a unit)
     Banach check m=1: |S^m x - 3d| = 7.70e-3 <= k^m d/8 = 2.26e-2 : True
     Banach check m=2: |S^m x - 3d| = 7.86e-6 <= k^m d/8 = 6.63e-3 : True
     Banach check m=3: |S^m x - 3d| = 8.44e-15 <= k^m d/8 = 1.94e-3 : True
     cell centre 0.5d is a fixed point: S(0.5d) - 0.5d = 0.0e0; nudged by 1e-6 it leaves: 3.20e-5 after 5 steps
    
    == Band: chirp f(t) = 0.3 + 0.8 t on a grid of d x d cells, d = 0.25 ==
      .......#
      .....o##
      ....##..
      ...##...
      ..##....
      o##.....
      #.......
      ........
     cells visited: 13 of 64 (a band, not the whole matrix)
    
    == Part B: twice-generative table (H_n, gamma_n), n <= 100000 ==
     lookup t!10 = (H = 2.928968254, secondary = 0.576383160974); recomputed by 10-term sum: 0.576383160974, equal to 1e-12: True
     lookup t!1000 = (H = 7.485470861, secondary = 0.577215581568); recomputed by 1000-term sum: 0.577215581568, equal to 1e-12: True
     lookup t!99999 = (H = 12.090136130, secondary = 0.577215664893); recomputed by 99999-term sum: 0.577215664893, equal to 1e-12: True
     lookup t!100000 = (H = 12.090146130, secondary = 0.577215664893); recomputed by 100000-term sum: 0.577215664893, equal to 1e-12: True
     cost: build once O(n); each later time lookup O(1); iteration costs O(n) per query.
    
    == Part C: CFL, 200 cells, smooth bump, 200 steps ==
     C = 0.50: max |u| after 200 steps = 5.141e-1 (start 1.000), max |g| = 1.0000 -> stable
     C = 0.90: max |u| after 200 steps = 7.070e-1 (start 1.000), max |g| = 1.0000 -> stable
     C = 1.00: max |u| after 200 steps = 1.000e0 (start 1.000), max |g| = 1.0000 -> stable
     C = 1.05: max |u| after 200 steps = 1.478e0 (start 1.000), max |g| = 1.1000 -> UNSTABLE
     C = 1.50: max |u| after 200 steps = 3.035e43 (start 1.000), max |g| = 2.0000 -> UNSTABLE
     C = 1.00 is the exact shift (each step moves the bump one cell, no smearing).

Gyroscope.lhs -- t8u deliverable 2b: gyroscope self-stabilisation, 1000 iterations
==================================================================================

Status: provisional, NOT PUBLISHED. Run: `runghc Gyroscope.lhs`.
Writes outputs/gyro_trace.csv (the line it draws behind itself).

Model (standard rigid-body mechanics, TRUE): body-frame angular momentum
L = I w with principal moments I1 < I2 < I3 = (1, 2, 3). Torque-free:

    dL/dt = L x w                                   (Euler's equations)

With internal dissipation (flexing, fuel slosh) we add a term that is
perpendicular to L, so |L| is exactly conserved while energy E = L.w/2
only decreases:

    dL/dt = L x w + g L x (L x w),   g >= 0
    dE/dt = w . dL/dt = g [ (L.w)^2 - |L|^2 |w|^2 ] <= 0   (Cauchy-Schwarz)

Consequence (the "major-axis rule", seen on Explorer 1 in 1958): the
only stable end state at fixed |L| with minimum energy is spin about
the axis of LARGEST inertia, E_min = |L|^2 / (2 I3). That is the real,
testable form of "self-stabilisation".

Integrator: RK4, fixed step. 1000 iterations per run.

\begin{code}
module Main where

import Text.Printf (printf)
import Data.List (foldl')

type V = (Double, Double, Double)

i1, i2, i3 :: Double
(i1, i2, i3) = (1, 2, 3)

add, sub, cross :: V -> V -> V
add (a,b,c) (x,y,z) = (a+x, b+y, c+z)
sub (a,b,c) (x,y,z) = (a-x, b-y, c-z)
cross (a,b,c) (x,y,z) = (b*z - c*y, c*x - a*z, a*y - b*x)

scale :: Double -> V -> V
scale k (a,b,c) = (k*a, k*b, k*c)

dotV :: V -> V -> Double
dotV (a,b,c) (x,y,z) = a*x + b*y + c*z

omega :: V -> V
omega (l1,l2,l3) = (l1 / i1, l2 / i2, l3 / i3)

rhs :: Double -> V -> V
rhs g l = let w = omega l in cross l w `add` scale g (cross l (cross l w))

rk4 :: Double -> Double -> V -> V
rk4 g h l =
  let k1 = rhs g l
      k2 = rhs g (l `add` scale (h/2) k1)
      k3 = rhs g (l `add` scale (h/2) k2)
      k4 = rhs g (l `add` scale h k3)
  in l `add` scale (h/6) (k1 `add` scale 2 k2 `add` scale 2 k3 `add` k4)

energy :: V -> Double
energy l = dotV l (omega l) / 2

angleTo :: V -> V -> Double
angleTo a b = acos (max (-1) (min 1 (abs (dotV a b) / sqrt (dotV a a * dotV b b)))) * 180 / pi

run :: Double -> Double -> V -> [V]
run g h l0 = take 1001 (iterate (rk4 g h) l0)
\end{code}

Part 1: torque-free spin about each axis (g = 0)
------------------------------------------------

Start with w = 1 rad/s on one axis plus a 0.01 rad/s nudge on the
others. Metric: the largest angle the spin axis wanders from where it
started, over 1000 steps of h = 0.02 s (20 s).

\begin{code}
part1 :: IO ()
part1 = do
  putStrLn "== Part 1: torque-free spin, 1000 RK4 steps, h = 0.02 s =="
  let cases = [ ("axis 1 (min I)", (1,0,0)), ("axis 2 (mid I)", (0,1,0)), ("axis 3 (max I)", (0,0,1)) ]
  mapM_ (\(name, ax@(a,b,c)) -> do
    let w0 = add ax (scale 0.01 (1 - a, 1 - b, 1 - c))
        l0 = (i1 * fst3 w0, i2 * snd3 w0, i3 * thd3 w0)
        traj = run 0 0.02 l0
        wander = maximum [ angleTo (omega l) ax | l <- traj ]
        e0 = energy l0; eN = energy (last traj)
        n0 = sqrt (dotV l0 l0); nN = sqrt (dotV (last traj) (last traj))
    printf " %s: max wander %.2f deg, energy drift %.1e, |L| drift %.1e -> %s\n"
      name wander (abs (eN - e0) / e0) (abs (nN - n0) / n0)
      (if wander < 5 then "stable" else "UNSTABLE (tumbles)" :: String)) cases
  where fst3 (x,_,_) = x
        snd3 (_,y,_) = y
        thd3 (_,_,z) = z
\end{code}

Part 2: self-stabilisation with internal damping
------------------------------------------------

Start spinning near the MIN-inertia axis (the "wrong" one), h = 0.05 s,
1000 steps (50 s), for two damping strengths: g = 0.05 (weak: not
finished after 1000 steps) and g = 0.5 (finished). g is a modelling
choice, reported as such. Metric: angle of w from axis 3, energy
vs the theoretical floor |L|^2 / (2 I3), and |L| drift.

\begin{code}
part2 :: IO [V]
part2 = part2g 0.05 >> part2g 0.5

part2g :: Double -> IO [V]
part2g g = do
  printf "\n== Part 2: internal damping g = %.2f, 1000 RK4 steps, h = 0.05 s ==\n" g
  let l0 = (1 * 1.0, 2 * 0.05, 3 * 0.05)
      traj = run g 0.05 l0
      n0 = sqrt (dotV l0 l0)
      emin = n0 * n0 / (2 * i3)
      report k = let l = traj !! k
                 in printf " step %4d: angle(w, axis 3) = %6.2f deg, E = %.5f (floor %.5f), |L| drift %.1e\n"
                      k (angleTo (omega l) (0,0,1)) (energy l) emin (abs (sqrt (dotV l l) - n0) / n0)
  mapM_ report [0, 100, 250, 500, 750, 1000]
  let monotone = and (zipWith (\a b -> energy b <= energy a + 1e-12) traj (drop 1 traj))
  printf " energy never increases: %s\n" (show monotone)
  return traj
\end{code}

Part 3: two coupled gyros (gyrational symbiosis as phase locking)
-----------------------------------------------------------------

Two rotors with spin phases p1, p2 and natural rates 1.0 and 1.1 rad/s,
coupled by K sin(p_j - p_i) (Kuramoto / Adler, TRUE standard model).
The phase difference d obeys d' = 0.1 - 2K sin d, so they lock iff
2K >= 0.1, at d* = asin(0.1 / 2K). 1000 Euler steps, h = 0.1 s.

\begin{code}
part3 :: IO ()
part3 = do
  putStrLn "\n== Part 3: two coupled rotors, 1000 steps, h = 0.1 s =="
  mapM_ (\k -> do
    let step (p1, p2) = ( p1 + 0.1 * (1.0 + k * sin (p2 - p1))
                        , p2 + 0.1 * (1.1 + k * sin (p1 - p2)) )
        (a, b) = foldl' (\s _ -> step s) (0, 2) [1 .. 1000 :: Int]
        d = b - a
        dWrapped = atan2 (sin d) (cos d) * 180 / pi
        pred' = if 2 * k >= 0.1 then printf "%.2f deg" (asin (0.1 / (2 * k)) * 180 / pi) else "none (drifts)" :: String
    printf " K = %.3f: final phase difference %.2f deg (wrapped), unwrapped %.1f rad, predicted lock %s\n"
      k dWrapped d pred') [0.02, 0.1, 0.3 :: Double]
\end{code}

Part 4: the line it draws behind itself
---------------------------------------

Pen = (0.004 * step + 0.25 * w1/|w|, 0.25 * w2/|w|) along the damped run
of Part 2 (g = 0.5): the pen moves right at constant speed while the spin axis
precesses, so it writes a line whose wobble (one deep dip during the
flip from axis 1 to axis 3) dies out as the body stabilises; it is a
single stroke, not many loops. This is a visualisation choice, not physics.

\begin{code}
part4 :: [V] -> IO ()
part4 traj = do
  let pts = [ let w@(a,b,_) = omega l; r = sqrt (dotV w w)
              in (0.004 * fromIntegral k + 0.25 * a / r, 0.25 * b / r) | (k, l) <- zip [0 :: Int ..] traj ]
  writeFile "outputs/gyro_trace.csv" (unlines ("step,x,y" : [ printf "%d,%.5f,%.5f" k x y | (k, (x, y)) <- zip [0 :: Int ..] pts ]))
  putStrLn "\n== Part 4: trace (ASCII, 72 cols) =="
  let grid = [ [ if any (\(x,y) -> round (x / 4.3 * 71) == c && round ((y + 0.27) / 0.54 * 13) == r) pts then '*' else ' '
               | c <- [0 .. 71 :: Int] ] | r <- [13, 12 .. 0 :: Int] ]
  mapM_ putStrLn grid

main :: IO ()
main = part1 >> part2 >>= \t -> part3 >> part4 t
\end{code}

Results: actual output of `runghc Gyroscope.lhs` (GHC 9.6.6, box, 2026-11-30 ET)
-------------------------------------------------------------------------

    == Part 1: torque-free spin, 1000 RK4 steps, h = 0.02 s ==
     axis 1 (min I): max wander 1.15 deg, energy drift 2.1e-14, |L| drift 2.4e-14 -> stable
     axis 2 (mid I): max wander 89.91 deg, energy drift 6.8e-12, |L| drift 3.4e-12 -> UNSTABLE (tumbles)
     axis 3 (max I): max wander 0.81 deg, energy drift 1.7e-13, |L| drift 6.7e-14 -> stable
    
    == Part 2: internal damping g = 0.05, 1000 RK4 steps, h = 0.05 s ==
     step    0: angle(w, axis 3) =  87.14 deg, E = 0.50625 (floor 0.17208), |L| drift 0.0e0
     step  100: angle(w, axis 3) =  86.30 deg, E = 0.50293 (floor 0.17208), |L| drift 7.6e-11
     step  250: angle(w, axis 3) =  89.11 deg, E = 0.49586 (floor 0.17208), |L| drift 3.7e-10
     step  500: angle(w, axis 3) =  86.78 deg, E = 0.47640 (floor 0.17208), |L| drift 8.9e-10
     step  750: angle(w, axis 3) =  82.91 deg, E = 0.44285 (floor 0.17208), |L| drift 1.5e-9
     step 1000: angle(w, axis 3) =  83.34 deg, E = 0.39432 (floor 0.17208), |L| drift 2.3e-9
     energy never increases: True
    
    == Part 2: internal damping g = 0.50, 1000 RK4 steps, h = 0.05 s ==
     step    0: angle(w, axis 3) =  87.14 deg, E = 0.50625 (floor 0.17208), |L| drift 0.0e0
     step  100: angle(w, axis 3) =  76.14 deg, E = 0.39369 (floor 0.17208), |L| drift 2.4e-9
     step  250: angle(w, axis 3) =  75.83 deg, E = 0.24766 (floor 0.17208), |L| drift 2.5e-9
     step  500: angle(w, axis 3) =   9.86 deg, E = 0.17322 (floor 0.17208), |L| drift 2.4e-9
     step  750: angle(w, axis 3) =   0.89 deg, E = 0.17209 (floor 0.17208), |L| drift 2.4e-9
     step 1000: angle(w, axis 3) =   0.06 deg, E = 0.17208 (floor 0.17208), |L| drift 2.4e-9
     energy never increases: True
    
    == Part 3: two coupled rotors, 1000 steps, h = 0.1 s ==
     K = 0.020: final phase difference -57.28 deg (wrapped), unwrapped 11.6 rad, predicted lock none (drifts)
     K = 0.100: final phase difference 30.00 deg (wrapped), unwrapped 0.5 rad, predicted lock 30.00 deg
     K = 0.300: final phase difference 9.59 deg (wrapped), unwrapped 0.2 rad, predicted lock 9.59 deg
    
    == Part 4: trace (ASCII, 72 cols) ==
                                                                            
                                                                            
                                                                            
                                                                            
                                                                            
           ***                       *                                      
        ***  **                 ***************            ************     
              **             ***              **************                
               **           **                                              
                *         ***                                               
                **       **                                                 
                 *     ***                                                  
                 *******                                                    
                                                                            

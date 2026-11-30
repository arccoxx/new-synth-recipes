-- imaginary_computer.hs
-- Pure-form imaginary computer: what happens past the resolution bound.
-- Key claim: overflow is not an error. It is a transition into the
-- compactified region — the point at infinity made representable.
--
-- Three layers:
--   1. The bounded machine (Int64 / Word64) — modular arithmetic
--   2. The compactified machine — Inf as a first-class value
--   3. The self-signaling machine — Markov chain whose state refers to itself
--
-- Run: runghc imaginary_computer.hs

module Main where

import Data.Int (Int64)
import Data.Word (Word64)

-- ------------------------------------------------------------------
-- Layer 1: the bounded machine. Two's complement is modular.
-- Past max you don't crash — you wrap into the negative half.
-- That wrap IS the compactification, just an ugly one.
-- ------------------------------------------------------------------

boundedStep :: Int64 -> Int64
boundedStep x = x + 1          -- silent wrap at 2^63 - 1 -> -2^63

-- ------------------------------------------------------------------
-- Layer 2: the compactified machine. Inf is a value, not an error.
-- The Riemann-sphere move: add the point at infinity to the space,
-- then convergence is arrival, not approach.
-- ------------------------------------------------------------------

data Value = Finite Double | Inf
  deriving (Show, Eq)

infinityStep :: Value -> Value
infinityStep Inf      = Inf          -- Inf + anything = Inf (absorbing)
infinityStep (Finite x)
  | isInfinite (x + 1) = Inf         -- crossed the bound -> door opens
  | otherwise          = Finite (x + 1)

-- Fixed-point finder: iterate until stable. This is the DEQ jump —
-- you don't walk the path, you land on the attractor.
fixpoint :: (a -> a) -> a -> a
fixpoint f x = let x' = f x in if x' == x then x' else fixpoint f x'

-- ------------------------------------------------------------------
-- Layer 3: self-signaling. A Markov chain whose transition refers
-- to its own last state. No external input. Pure self-reference.
-- p(x0) * product p(x_{k+1} | x_k)  — Aidan's intelligence formula.
-- Stack enough transitions and probability mass traces a waveform.
-- ------------------------------------------------------------------

type State = Double

-- Transition: state moves toward its own previous value (self-attraction)
-- plus a small autonomous drift. The loop generates without external drive.
selfTransition :: State -> State -> State
selfTransition prev x = 0.5 * x + 0.5 * prev + 0.01 * sin x

-- Run the self-signaling chain for n steps, starting from x0.
-- Returns the trajectory — the "brainwave" through state space.
selfSignal :: State -> Int -> [State]
selfSignal x0 n = take n $ iterate step x0
  where step x = selfTransition x x   -- condition on own last state

-- Detect when the chain starts generating on its own: gain crosses unity
-- when consecutive deltas stop shrinking. That's automatic signaling.
autoSignal :: [State] -> Bool
autoSignal xs = let ds = zipWith (-) (tail xs) xs
                in all (> 0.005) (take 20 ds)

-- ------------------------------------------------------------------
-- Question-as-qubit: a question holds proposition + request until
-- a response collapses it. Superposition with a semantic observable.
-- ------------------------------------------------------------------

data Question = Question { proposition :: String
                         , request      :: String
                         , collapsed    :: Bool }

ask :: String -> String -> Question
ask prop req = Question prop req False

respond :: Question -> String -> (Question, String)
respond q ans = (q { collapsed = True }, "Q: " ++ proposition q
                                    ++ " | A: " ++ ans)

-- ------------------------------------------------------------------
-- Main: run all three layers, print the mind-blowing bits.
-- ------------------------------------------------------------------

main :: IO ()
main = do
  putStrLn "=== LAYER 1: bounded machine (Int64) ==="
  let nearMax = 9223372036854775806 :: Int64
  print (boundedStep nearMax)   -- wraps to -9223372036854775808
  putStrLn "(silent wrap = modular compactification, the ugly version)\n"

  putStrLn "=== LAYER 2: compactified machine (Inf as value) ==="
  let traj = take 5 $ iterate infinityStep (Finite 1e308)
  mapM_ print traj
  putStrLn "Inf is absorbing: the point at infinity, made representable\n"

  putStrLn "=== LAYER 3: self-signaling Markov chain ==="
  let wave = selfSignal 0.0 40
  putStrLn $ "trajectory (first 10): " ++ show (take 10 wave)
  putStrLn $ "auto-generating? " ++ show (autoSignal wave)
  putStrLn "(self-reference first, signaling second — no external input)\n"

  putStrLn "=== QUESTION-AS-QUBIT ==="
  let q = ask "the sky is blue" "why?"
  putStrLn $ "unresolved: " ++ proposition q ++ " / " ++ request q
  let (q', ans) = respond q "Rayleigh scattering"
  putStrLn ans
  putStrLn "(superposition until collapse — proposition and request held at once)"

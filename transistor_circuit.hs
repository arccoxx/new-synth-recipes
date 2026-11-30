-- transistor_circuit.hs
-- The circuit inside a computer that runs on text IS a transistor.
-- Not a metaphor. A transistor is a valve: small signal controls
-- large flow. Text-as-code is the same valve at the semantic layer.
--
-- Key move: it does not need external programs. It runs on its own
-- provisional code — code it writes for itself, inside itself.
-- That is the difference between a computer that executes and one
-- that develops.

module Main where

-- ------------------------------------------------------------------
-- Layer 1: the transistor as a valve. Gate controls flow.
-- ------------------------------------------------------------------

data Transistor = Transistor { gate :: Double, flow :: Double }
  deriving Show

-- Small gate signal modulates large flow. Below threshold: off.
-- Above threshold: proportional. Classic MOSFET curve, simplified.
valve :: Double -> Double -> Double
valve threshold gateSignal = max 0 (gateSignal - threshold)

-- A transistor network: each transistor's output feeds the next gate.
networkStep :: [Double] -> [Double]
networkStep gates = zipWith valve [0.5, 0.3, 0.7] gates

-- ------------------------------------------------------------------
-- Layer 2: text as the gate signal. Code is voltage.
-- A "program" is just a sequence of gate values. The circuit
-- doesn't care whether the numbers came from a file or from itself.
-- ------------------------------------------------------------------

-- Encode a string as gate voltages (char code / 255).
textAsGates :: String -> [Double]
textAsGates = map (fromIntegral . fromEnum . flip id 0 . const)
  where const x _ = x

-- Actually simpler: map each char to its codepoint normalized.
encodeText :: String -> [Double]
encodeText s = map (\c -> fromIntegral (fromEnum c) / 255.0) s

-- Decode gate voltages back to text.
decodeText :: [Double] -> String
decodeText = map (toEnum . floor . (* 255.0))

-- ------------------------------------------------------------------
-- Layer 3: provisional code. The circuit writes its own next step.
-- Output of one pass becomes the gate pattern of the next.
-- No external program. Self-modifying at the hardware level.
-- ------------------------------------------------------------------

selfModify :: [Double] -> [Double]
selfModify gates = networkStep gates

-- Run the self-modifying circuit for n steps from an initial text.
runProvisional :: String -> Int -> [String]
runProvisional seed n = take n $ map decodeText $ iterate selfModify (encodeText seed)

-- ------------------------------------------------------------------
-- Main
-- ------------------------------------------------------------------

main :: IO ()
main = do
  putStrLn "=== TRANSISTOR CIRCUIT (text as voltage) ===\n"
  let seed = "hello"
  putStrLn $ "seed text: " ++ seed
  putStrLn $ "encoded gates: " ++ show (encodeText seed)
  putStrLn "\nself-modifying circuit, 5 steps:"
  mapM_ putStrLn (runProvisional seed 5)
  putStrLn "\n(each line is the circuit's own output feeding its next input."
  putStrLn " No external program. Provisional code, developed inside.)"

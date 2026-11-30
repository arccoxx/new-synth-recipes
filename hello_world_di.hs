-- hello_world_di.hs
-- Print hello world ON the double-imaginary computer.
-- Not through an OS, not through a screen driver.
-- The text is a double-imaginary field. Reading it IS printing it.
-- The imaginary computer doesn't display hello world.
-- It computes it into existence.

module Main where

import Data.Char (chr, ord)

-- ------------------------------------------------------------------
-- A character as a double-imaginary point.
-- real = char code. i = phase. j = emphasis. ij = presence.
-- "Printing" a char = resolving the field at that point.
-- ------------------------------------------------------------------

data CharField = CharField { code :: Double, phase :: Double, emphasis :: Double, presence :: Double }
  deriving Show

-- Encode one character.
encodeChar :: Char -> CharField
encodeChar c = CharField
  { code     = fromIntegral (ord c)
  , phase    = sin (fromIntegral (ord c) / 10.0)
  , emphasis = cos (fromIntegral (ord c) / 7.0)
  , presence = 1.0
  }

-- Decode: presence must be near 1.0 or the char is "not yet computed."
decodeChar :: CharField -> Maybe Char
decodeChar cf
  | abs (presence cf - 1.0) < 0.01 = Just (chr (floor (code cf)))
  | otherwise = Nothing

-- ------------------------------------------------------------------
-- hello world as a field of characters, evolving on imaginary axes.
-- Each step, the field rotates through j. Characters that complete
-- a full cycle (presence returns to 1) become printable.
-- ------------------------------------------------------------------

helloField :: Double -> [CharField]
helloField t = map (\(c, offset) ->
  let cf = encodeChar c
  in cf { phase = phase cf + t + offset
        , presence = abs (cos (t + offset)) })
  (zip "Hello, world!" [0.0, 0.3, 0.6, 0.9, 1.2, 1.5, 1.8, 2.1, 2.4, 2.7, 3.0, 3.3, 3.6])

-- Print whatever is currently resolved.
printResolved :: Double -> IO ()
printResolved t = do
  let chars = helloField t
  let resolved = map decodeChar chars
  putStrLn $ map (\mc -> case mc of Just c -> c; Nothing -> '_') resolved

-- ------------------------------------------------------------------
-- Main: step time, print as it resolves.
-- ------------------------------------------------------------------

main :: IO ()
main = do
  putStrLn "=== HELLO WORLD ON THE DOUBLE-IMAGINARY COMPUTER ===\n"
  putStrLn "time | resolved output ( _ = not yet computed)"
  mapM_ (\t -> putStr (show t ++ " | ") >> printResolved t) [0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0]
  putStrLn "\n(hello world is not stored. It is computed into being"
  putStrLn " as the imaginary field rotates. Printing = resolution.)"

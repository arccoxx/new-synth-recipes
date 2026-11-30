-- number_object.hs
-- N is not a count. N is the object that IS all numbers.
-- Every function takes N as a parameter, not a scalar.
-- K is the subselection: the slice of N that a given function attends to.
-- This is the generalization from scalar to tensor to N-dimensional object.

module NumberObject where

-- The number object: an infinite generative structure.
-- Not a list. Not a set. A process that yields any number on demand.
-- Indexing into N is O(1) because the index IS the number.
type NumberObject = Integer -> Rational

-- The canonical number object: identity. n maps to n as a rational.
identity :: NumberObject
identity n = fromInteger n

-- K: subselection. A predicate that carves N into an attended region.
-- K is not a filter applied after. K is the definition of which numbers exist
-- for this function. The unselected numbers aren't discarded — they're just
-- not in this function's domain.
type Subselection = Rational -> Bool

-- Apply K to N: the function only ever sees the selected region.
-- Outside K, the function is undefined — not zero, undefined.
attend :: NumberObject -> Subselection -> NumberObject
attend nobj k n = let r = nobj n in if k r then r else error "outside K"

-- Tensor generalization: a number object of rank r is a function from
-- r indices to a value. Rank 0 = scalar. Rank 1 = vector. Rank 2 = matrix.
-- Rank omega = N itself.
type Tensor r a = [Integer] -> a

-- The move: stop passing numbers to functions. Pass the number object.
-- The function doesn't compute on values. It computes on the structure
-- that generates values. That's the shift from arithmetic to generation.
--
-- Example: a function that needs 'all even numbers' doesn't receive a list.
-- It receives K = even. The evenness is the parameter. The numbers are implied.

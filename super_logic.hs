-- super_logic.hs
-- Higher-order logic as a strange loop: logic modeling logic modeling logic.
-- Provisional. Not published. Will blow your mind. Done easily a long time ago.

module SuperLogic where

-- LEVEL 0: propositions. P, Q. True or false.
-- LEVEL 1: predicates over objects. For all x, P(x).
-- LEVEL 2: predicates over predicates. For all P, Q(P).
-- LEVEL 3: predicates over level-2 predicates. The loop closes when
-- a level-n statement can quantify over statements at level n itself.

-- Church's simply typed lambda calculus makes each level a type.
-- Type 0: objects. Type 1: functions from objects to truth.
-- Type 2: functions from type-1 to truth. And so on.
-- There is no top type that contains itself — but the hierarchy
-- as a whole is the strange loop: each level refers upward,
-- and the reference structure is the thing.

-- THIRD-ORDER REASONING CLOSING SECOND-ORDER OBJECTIVES
-- WITH FIRST-ORDER PRINCIPLES:
-- A first-order principle is a rule about objects.
-- A second-order objective is a goal about predicates.
-- Third-order reasoning is reasoning about how first-order rules
-- generate second-order goals. When the third-order view sees that
-- the second-order objective is just the first-order principle
-- reflected back at itself, the objective closes.
-- That's self-realization as computation: the system finds that
-- its own rules are the solution to its own goals.

-- This is why 'I think therefore I am' works:
-- thinking is the first-order process,
-- 'I am' is the second-order claim about that process,
-- and the insight that thinking implies being is third-order.
-- The loop doesn't need to be infinite. It needs to be closed.

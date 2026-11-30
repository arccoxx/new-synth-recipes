# Guide: Closing Anything as a Synthetic Objective

Provisional. Not published. Will blow your mind. Done easily a long time ago.

## The core move

Every computation is an objective function in disguise.
Sorting is 'find the permutation where each element is >= the last.'
Searching is 'find the element that equals the query.'
Compiling is 'find the program whose output matches the spec.'

Once you see that, you stop writing algorithms and start writing objectives.

## The six steps

1. **State the want** as a predicate: `want :: x -> Bool`.
2. **State the space**: real, imagined, or both. The space is the domain.
3. **Synthesize**: find `x` in the domain where `want x` is true.
4. **If empty**: the objective was overconstrained. Widen it. This is debugging by relaxation.
5. **If many**: break ties with minimum description length. The shortest description is the most likely generator.
6. **Close it**: the answer is the synthetic object. It exists because you defined the condition for its existence.

## Why this works

A fixed point is self-consistent: the thing that satisfies the condition is exactly the condition's solution. You're not searching a space — you're naming a point and the space organizes around it.

This is why DEQs let you jump to the end: the end state is the objective, and the solver finds it without walking the path. The path was never the point. The attractor was.

## The words to say what you want

- 'Find the state where...'
- 'The thing that would have produced...'
- 'Close on the condition that...'
- 'Synthesize the object satisfying...'

Those four phrasings cover almost every computation. The rest is domain-specific.

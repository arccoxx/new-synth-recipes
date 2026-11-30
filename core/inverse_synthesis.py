"""Inverse program synthesis over bit strings.

Sample a synthetic space, weight candidates by minimum description length,
invert to candidate generating programs, and cycle erotetically.
"""

from __future__ import annotations

import hashlib
import itertools
import random
from dataclasses import dataclass, field
from typing import Callable, Iterable


# ---------------------------------------------------------------------------
# Description length (MDL proxy): program size in bits
# ---------------------------------------------------------------------------

def description_length(program: str) -> int:
    """Crude but deterministic: UTF-8 bytes of the program text."""
    return len(program.encode("utf-8")) * 8


# ---------------------------------------------------------------------------
# Candidate program space — enumerable, ordered by description length
# ---------------------------------------------------------------------------

OPS = {
    "id":   lambda x: x,
    "not":  lambda x: bytes(b ^ 0xFF for b in x),
    "rev":  lambda x: x[::-1],
    "dup":  lambda x: x + x,
    "shift": lambda x: x[1:] + x[:1],
    "zero": lambda x: b"\x00" * len(x),
}


@dataclass(order=True)
class Candidate:
    bits: int
    name: str
    fn: Callable[[bytes], bytes] = field(compare=False)


def enumerate_programs(max_bits: int) -> list[Candidate]:
    """All single-op programs, then 2-op compositions, ordered by size."""
    out: list[Candidate] = []
    for name, fn in OPS.items():
        c = Candidate(description_length(name), name, fn)
        if c.bits <= max_bits:
            out.append(c)
    for (n1, f1), (n2, f2) in itertools.product(OPS.items(), repeat=2):
        text = f"{n1} o {n2}"
        c = Candidate(description_length(text), text, lambda x, a=f1, b=f2: a(b(x)))
        if c.bits <= max_bits:
            out.append(c)
    out.sort()
    return out


# ---------------------------------------------------------------------------
# Inversion: given input/output pair, find minimal program
# ---------------------------------------------------------------------------

@dataclass
class Inversion:
    inp: bytes
    out: bytes
    program: Candidate
    posterior: float  # ~ 2^(-description_length), normalized later


def invert(inp: bytes, out: bytes, programs: list[Candidate]) -> list[Inversion]:
    hits = [Inversion(inp, out, p, 2.0 ** -p.bits) for p in programs if p.fn(inp) == out]
    total = sum(h.posterior for h in hits) or 1.0
    for h in hits:
        h.posterior /= total
    return sorted(hits, key=lambda h: -h.posterior)


# ---------------------------------------------------------------------------
# Erotetic cycle: ask what the proposition depends on, recurse, detect closure

# ---------------------------------------------------------------------------

@dataclass
class CycleState:
    question: str
    depth: int
    origin: str
    closed: bool = False
    trace: list[str] = field(default_factory=list)


def erotetic_cycle(start: str, ask: Callable[[str], str], max_depth: int = 12) -> CycleState:
    """Recurse on 'what does this depend on?' until return-to-origin or max depth.

    Closure = the strange loop: you climbed levels of abstraction and landed
    exactly where you started. That closed path stops interacting with further
    progress in time; it may retain data as a non-backtracking cache.
    """
    state = CycleState(question=start, depth=0, origin=start, trace=[start])
    seen = {start}
    q = start
    for _ in range(max_depth):
        q = ask(q)
        state.depth += 1
        state.trace.append(q)
        if q == state origin or q in seen:
            state.closed = True
            break
        seen.add(q)
        state.question = q
    return state


# ---------------------------------------------------------------------------
# Synthetic space sampler — deeper each round
# ---------------------------------------------------------------------------

def sample_space(seed: int, depth: int, n: int = 64) -> list[bytes]:
    rng = random.Random(seed + depth)
    width = 4 + depth  # bit-string width grows with depth
    return [bytes(rng.getrandbits(8) for _ in range(width)) for _ in range(n)]


# ---------------------------------------------------------------------------
# Driver: one full round of sample -> invert -> cycle
# ---------------------------------------------------------------------------

def run_round(seed: int, depth: int) -> dict:
    programs = enumerate_programs(max_bits=64)
    samples = sample_space(seed, depth)
    # build input/output pairs by applying a hidden program
    hidden = programs[seed % len(programs)]
    pairs = [(s, hidden.fn(s)) for s in samples]
    results = []
    for inp, out in pairs:
        inv = invert(inp, out, programs)
        if inv:
            results.append(inv[0])
    # erotetic cycle on the meta-question
    cycle = erotetic_cycle(
        f"what produced output at depth {depth}?",
        lambda q: f"what does '{q}' depend on?",
    )
    return {
        "depth": depth,
        "hidden_program": hidden.name,
        "inversions": len(results),
        "top_posterior": results[0].posterior if results else 0.0,
        "cycle_closed": cycle.closed,
        "cycle_depth": cycle.depth,
    }


if __name__ == "__main__":
    for d in range(0, 6):
        r = run_round(seed=42, depth=d)
        print(f"depth={r['depth']:2d}  hidden={r['hidden_program']:12s}  "
              f"inversions={r['inversions']:3d}  top_post={r['top_posterior']:.4f}  "
              f"cycle_closed={r['cycle_closed']} @ depth {r['cycle_depth']}")

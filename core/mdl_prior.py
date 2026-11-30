"""Minimum description length as a prior over programs.

Solomonoff's insight: the probability of a string is dominated by the shortest
program that prints it. P(x) ~ 2^(-|P_min(x)|). This module makes that
operational for bit-string inversion.
"""

from __future__ import annotations

import math
from collections import Counter


def kolomogorov_proxy(data: bytes, dictionary: dict[bytes, str]) -> tuple[int, str]:
    """Shortest dictionary entry that reproduces data. Returns (bits, name)."""
    best_bits = len(data) * 8 + 8  # raw encoding + length tag
    best_name = "<raw>"
    for pattern, name in dictionary.items():
        if pattern == data:
            bits = len(name.encode()) * 8
            if bits < best_bits:
                best_bits, best_name = bits, name
        elif pattern and len(data) % len(pattern) == 0 and data == pattern * (len(data) // len(pattern)):
            bits = len(name.encode()) * 8 + 16  # name + repeat count
            if bits < best_bits:
                best_bits, best_name = bits, f"{name} x {len(data)//len(pattern)}"
    return best_bits, best_name


def algorithmic_probability(data: bytes, dictionary: dict[bytes, str]) -> float:
    """2^(-K_proxy(data)), unnormalized."""
    bits, _ = kolomogorov_proxy(data, dictionary)
    return 2.0 ** -bits


def normalize(scores: dict[bytes, float]) -> dict[bytes, float]:
    total = sum(scores.values()) or 1.0
    return {k: v / total for k, v in scores.items()}


def entropy_bits(probs: dict) -> float:
    return -sum(p * math.log2(p) for p in probs.values() if p > 0)

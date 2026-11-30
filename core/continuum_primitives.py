"""Continuum synthesis primitives.

One span of time + one moment. From those two, generate the rest by
iteration, not enumeration. These are the minimal objects the rest of
new-synth-recipes composes over.
"""

from __future__ import annotations

from dataclasses import dataclass
import math


@dataclass(frozen=True)
class Moment:
    """A single point. No duration. The unit of 'now'."""
    t: float


@dataclass(frozen=True)
class Span:
    """A duration. No distinguished point. The unit of 'how long'."""
    dt: float

    def __post_init__(self):
        assert self.dt > 0


@dataclass
class Trajectory:
    """Span unfolded into moments. The continuum between two endpoints."""
    start: Moment
    span: Span
    steps: int

    @property
    def dt(self) -> float:
        return self.span.dt / self.steps

    def moments(self) -> list[Moment]:
        return [Moment(self.start.t + i * self.dt) for i in range(self.steps + 1)]

    def fold(self, f, init):
        """Process the trajectory through an operator. Time synthesis = fold."""
        acc = init
        for m in self.moments():
            acc = f(acc, m)
        return acc


def dilate(span: Span, factor: float) -> Span:
    """Stretch or compress a span. Hierarchical stacking = iterated dilation."""
    return Span(span.dt * factor)


def harmonic_span(fundamental: Span, n: int) -> Span:
    """nth harmonic: duration / n. Music theory's division scheme as time arithmetic."""
    return Span(fundamental.dt / n)


def imaginary_time_step(span: Span) -> complex:
    """One step in the imaginary direction. Negative time = inversion;
    imaginary time = analytic continuation. Both are just other axes
    through the same generating structure."""
    return complex(0, span.dt)

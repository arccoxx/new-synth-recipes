# FM equations — where the nonlinearity hides

Carrier: cos(omega-c * t).
FM: phase = omega-c*t + beta * integral(m(tau) d tau).
Output: cos(of that whole phase).

Bessel expansion: infinite sum of sidebands at message-frequency spacing,
each weighted by J-n(beta). As beta grows, energy spreads across more
sidebands. Spectrum stops looking like one tone.

The nonlinear term is NOT in the phase equation. It is in the Bessel
weighting. That is the whole trick: linear phase accumulation, nonlinear
spectral consequence. Any emergent potential in a loaded FM system hides
in that weighting — the sideband structure is where the continuum lives.

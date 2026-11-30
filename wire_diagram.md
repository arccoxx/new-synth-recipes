# One wire, A -> B — NOT PUBLISHED

Provisional proof-of-concept. Done easily, a long time ago. Numbers: `runghc wire_single.hs`. Picture: `figures/wire_single.png`.

```
   A (emitter)                                   B (receiver)
   ~ source  ===============================  [load R + self-C Cp]
     |            one wire, no 2nd metal           |
     |   E lines leave the wire  |  |  |  |  |     |
     |   Jd = eps dE/dt          v  v  v  v  v     |
   ..:.......... earth / surroundings / space ......:..
        displacement return: no 2nd wire, no conduction loop

  open end at B, length lambda/4:
  z:   A=0          lambda/8          B=lambda/4
  |V|: node  ...............................  ANTINODE
  |I|: ANTINODE .............................  node
```

## Claim 1. You need no second conductor and no conduction-current loop.

Ampère–Maxwell: `curl H = J + dD/dt`. Take the divergence: `div J + d(rho)/dt = 0`.
Current entering the far end charges it: `i = dQ/dt = C dv/dt` (`C` = self + stray capacitance of B).
That charge's E lines end on earth, walls, or far space. Their changing flux `eps dE/dt` is the return.
So the loop still closes — through the field, not a wire. Energy rides the field: Poynting `S = E x H`.
**Verdict: TRUE for AC.** At DC `dv/dt = 0`, so `i = 0`: no return, no power. **FALSE at DC.**

## Claim 2. The line equations (lossless, harmonic `e^{jwt}`; here j = engineering sqrt(-1), not the DI j)

1. `dV/dz = -L' dI/dt`, `dI/dz = -C' dV/dt` (telegrapher).
2. Phasors: `dV/dz = -jwL' I`, `dI/dz = -jwC' V`.
3. Differentiate the first: `d2V/dz2 = -jwL' dI/dz = -jwL'(-jwC' V) = j^2 w^2 L'C' V = -w^2 L'C' V`.
4. So `d2V/dz2 + beta^2 V = 0`, `beta = w sqrt(L'C')`, `vp = w/beta = 1/sqrt(L'C')`, `lambda = 2pi/beta`.
5. Solution: `V(z) = V+ e^{-j beta z} + V- e^{+j beta z}`.
6. Z0: put `V = V+ e^{-j beta z}` in step 2: `-j beta V = -jwL' I`, so `I = beta V/(wL') = sqrt(L'C')/L' V = V / sqrt(L'/C')`.
   **`Z0 = V+/I+ = sqrt(L'/C')`.** Backward wave flips sign: `I(z) = (V+/Z0) e^{-j beta z} - (V-/Z0) e^{+j beta z}`.
7. Wire radius a at height h over a return plane (a << h): `L' = (mu0/2pi) ln(2h/a)`, `C' = 2pi eps0/ln(2h/a)`,
   `Z0 = (1/2pi) sqrt(mu0/eps0) ln(2h/a) ~= 60 ln(2h/a)`. a = 1 mm, h = 10 m: **Z0 = 593.8 ohm**, vp = c.
   With no plane at all, h is "where the field lines end": Z0 is defined only up to that log. Honest limit.
**Verdict: standard. TRUE.**

## Claim 3. Nodes and antinodes

- Open end (`I = 0`): current node, voltage antinode, `Gamma = +1`.
- Short (`V = 0`): voltage node, current antinode, `Gamma = -1`.
- Node to next antinode: `lambda/4`. Node to node: `lambda/2`.
- Input of an open line: `Zin = Z0 (ZL + j Z0 tan bl)/(Z0 + j ZL tan bl)`; `ZL -> inf` gives `Zin = -j Z0 cot(bl)`.
  At `l = lambda/4`, `bl = pi/2`, `cot = 0`, **`Zin = 0`: looks like a series resonance** at A.
**Verdict: TRUE** (program prints |V| 0 -> 2, |I|Z0 2 -> 0, Zin = 0).

## Claim 4. A standing wave alone moves NO net energy.

`P = 1/2 Re(V I*)`. Write `V- = Gamma V+`:
`V I* = (|V+|^2/Z0) [1 - |Gamma|^2 + (Gamma e^{2j bz} - conj(Gamma e^{2j bz}))]`.
The bracketed pair is `2j Im(...)`: purely imaginary. So **`P = |V+|^2/(2 Z0) (1 - |Gamma|^2)`**, same at every z.
- `|Gamma| = 1` (open, no loss): **P = 0 W.** Energy sloshes between E and H locally. Nothing arrives.
- 3 kohm at B, `|Gamma| = 0.67`, `V+ = 100 V`: **P = 4.646 W** at every z (program checks four points).
**Verdict: TRUE.** "Totally energetic" standing line = full of stored energy, zero net flow. Flow needs `|Gamma| < 1`.

## Claim 5. Minimal conditions for energy to move A -> B

1. Time-varying source (w > 0). DC fails (Claim 1).
2. A return for Ampère: displacement current to earth / surroundings, or the load's self- and stray C.
3. A load at B that absorbs (or radiates): `Re(V I*) > 0`, i.e. `|Gamma| < 1`.
4. Optional, practical: resonate the tiny C. `Cp = 10 pF` at 1 MHz has `|X| = 1/(wC) = 15.9 kohm`.
   Series `L = 1/(w^2 Cp) = 2.533 mH` cancels it; then `I = Vs/R` (0.2 A for 10 V, 50 ohm), `P = I^2 R/2 = 1.0 W`.
   Price: `|V_Cp| = I/(wCp) = 3183 V` peak on the terminal. That is Tesla's high-voltage signature.
**Verdict: TRUE** (all four numbers from `wire_single.hs`).

## Prior art (brief, not conflated)

- **Tesla, 1891–93 lectures** (Columbia/AIEE 1891, IEE London 1892, Franklin Inst. & NELA 1893): motors and
  single-terminal lamps run through one wire, no return wire; return is the load's self- and parasitic
  capacitance, made large by resonance. (Wikipedia, "Single-wire transmission line".) **This is our diagram.**
- **Tesla 1897 patent; SWER** (Mandeno, NZ, ~1925): one wire plus ground electrodes. The **earth is the second
  conductor** — a conduction loop through soil. Different system. (Wikipedia, "Single-wire earth return".)
- **Goubau line** (Goubau 1950, after Sommerfeld 1899 and Harms 1907): dielectric-coated single wire guiding a
  TM surface wave, UHF and up, conical launchers. Coating slows the wave below c so fields are evanescent and it
  does not radiate. Its impedance is the surface-wave mode impedance, not the two-wire Z0 above. No number given here.

## What we can do now
Plug any `a, h, f, ZL` into `wire_single.hs`. The one honest rule: a wire carries a field, and the field closes the loop.

# Formal proof scaffolding, t8u (provisional, NOT PUBLISHED)

Status per item: **checked** = verified by a runnable property in a .lhs file;
**paper** = the standard proof is cited or sketched; **target** = a theorem to state in Lean, Agda or Coq.
New file. `formal_proofs.md` is unchanged.

| # | Statement | Where | Status |
|---|---|---|---|
| 1 | Banach: k-contraction on a complete space => unique x*, and abs(x_n - x*) <= k^n/(1-k) abs(x_1 - x_0) | SimSuite (T x = 1/(1+x), k = 4/9); WaveFix (soft map, k = 0.2929) | checked + paper |
| 2 | 1/(2(N+1)) < H_N - ln N - gamma < 1/(2N) | SimSuite Sim 7 (N = 10 ... 10^6) | checked + paper |
| 3 | H(uniform on L^n) = n log2 L, which is the maximum | SimSuite Sim 3 | checked + paper (Gibbs inequality) |
| 4 | Grover: P = sin^2((2k+1) theta), theta = asin(N^-1/2); Omega(sqrt N) queries are needed (BBBZ 1997) | SimSuite Sim 1 (full state vector agrees at n = 10, 12) | checked + paper |
| 5 | Convolution of distributions is bilinear; D_1 * ... * D_n = Uniform{m/2^n} | DyadicDie Part A (exact Rationals) | checked; target: Lean `Finset` sum |
| 6 | A smoothstep blend of two C1 functions is C1 | DyadicDie Part B | checked numerically + paper |
| 7 | Uniform Catmull-Rom is C1 at the knots | DyadicDie Part C (turn angle shrinks about 10x per 10x refinement) | checked numerically + paper |
| 8 | Upwind scheme: abs(g)^2 = 1 - 2C(1-C)(1-cos k dx), stable iff 0 <= C <= 1 | WaveFix Part C | checked + paper |
| 9 | Dissipative Euler flow keeps abs(L) and has dE/dt <= 0; the max-inertia axis is the attractor | Gyroscope Part 2 | checked; target: Lyapunov proof |
| 10 | h(t) = sin^2(pi t) gives h . D = L . h (doubling to logistic, r = 4) | LiterateMath section 9 | checked + paper (2 sin cos identity) |
| 11 | Velocity Verlet is time-reversible | LiterateMath section 7 (returns to 1e-14) | checked + paper |
| 12 | Fejer means of a bounded function stay within its bounds (no Gibbs overshoot) | LiterateMath section 13 | checked + paper (positive kernel) |
| 13 | Totality: every function in the t8u .lhs files terminates on all inputs | stated per file | paper; target: Agda `--safe` port |
| 14 | gamma is irrational | none | **OPEN** (unproven) |

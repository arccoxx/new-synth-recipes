# t8u figures (provisional, NOT PUBLISHED)

Made by `make_figures.py`, using only the CSVs the .lhs programs write.

## grover_ratio.png
- **Caption:** Classical queries ((N+1)/2) divided by Grover queries k, for n = 2 to 30 qubits. Red marks: the stated 5x and 600,000x.
- **Takeaway:** the real ratio is 20.5x at 10 qubits and 20,861.5x at 30. It grows as about (2/π)√N.
- **What we can do now:** quote √N as the benchmark, and never quote wall-clock time from a classical simulation as a speedup.

## gamma_convergence.png
- **Caption:** H_N − ln N − γ for N = 10 to 10^6, with the 1/(2N) line.
- **Takeaway:** at N = 100,000 the sum gives 0.577220665, an error of 5.0e-6, which is exactly the 1/(2N) term.
- **What we can do now:** use the Euler–Maclaurin correction (error ~1e-14) whenever γ is needed fast.

## gyro_trace.png
- **Caption:** the pen trace from the damped rigid body (g = 0.5) over 1000 RK4 steps.
- **Takeaway:** the wobble dies out as the spin moves from 87.1° to 0.06° off the max-inertia axis. |L| holds to 2e-9.
- **What we can do now:** use the dissipative Euler model as a tested self-stabiliser for stroke and trace generators.

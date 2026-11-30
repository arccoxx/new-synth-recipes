# make_figures.py -- plots the CSVs written by the .lhs programs (no new numbers)
import csv, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
plt.rcParams.update({"font.size": 15})
rd = lambda f: list(csv.DictReader(open(f)))

g = rd("outputs/grover.csv")
n = [int(r["n"]) for r in g]; ratio = [float(r["ratio"]) for r in g]
fig, ax = plt.subplots(figsize=(7, 8))
ax.semilogy(n, ratio, "o-", lw=3, label="real query ratio ((N+1)/2) / k")
ax.semilogy([10, 30], [5, 600000], "rx", ms=16, mew=4, label="stated: 5x, 600,000x")
for x, y in [(10, 20.5), (30, 20861.5)]:
    ax.annotate(f"{y:,.1f}x", (x, y), textcoords="offset points", xytext=(-70, 12), fontsize=15)
ax.set_xlabel("qubits n"); ax.set_ylabel("classical / Grover queries")
ax.set_title("Grover: ~(2/pi) sqrt(N), not 600,000x", fontsize=15)
ax.legend(fontsize=12, loc="upper left"); ax.grid(alpha=.3)
fig.tight_layout(); fig.savefig("figures/grover_ratio.png", dpi=110)

t = rd("outputs/gyro_trace.csv")
fig, ax = plt.subplots(figsize=(7, 6))
ax.plot([float(r["x"]) for r in t], [float(r["y"]) for r in t], lw=2)
ax.set_title("Gyro pen trace, 1000 steps: wobble dies out\nas spin locks to max-inertia axis (87.1 -> 0.06 deg)", fontsize=14)
ax.set_xlabel("pen x (moves right each step)"); ax.set_ylabel("pen y"); ax.grid(alpha=.3)
fig.tight_layout(); fig.savefig("figures/gyro_trace.png", dpi=110)

e = rd("outputs/gamma.csv")
N = [float(r["N"]) for r in e]; err = [float(r["err"]) for r in e]
fig, ax = plt.subplots(figsize=(7, 7))
ax.loglog(N, err, "o", ms=12, label="H_N - ln N - gamma (Haskell run)")
ax.loglog(N, [1 / (2 * x) for x in N], "-", lw=2, label="1/(2N) bound")
ax.set_xlabel("N"); ax.set_ylabel("error"); ax.grid(alpha=.3); ax.legend(fontsize=12)
ax.set_title("gamma: 0.577220665 at N=100,000\nerror = 1/(2N) = 5e-6", fontsize=14)
fig.tight_layout(); fig.savefig("figures/gamma_convergence.png", dpi=110)

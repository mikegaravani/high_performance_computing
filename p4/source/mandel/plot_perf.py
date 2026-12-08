# /// script
# requires-python = "==3.12.*"
# dependencies = ["matplotlib>=3.9", "numpy>=2.0"]
# ///

import matplotlib.pyplot as plt
import numpy as np


def plot_perf(ax, rank, time, param_dict):
    out = ax.bar(rank, time, **param_dict)
    return out


if __name__ == "__main__":
    fig, ax = plt.subplots(layout="constrained")

    nprocs, rank, time = np.loadtxt("perf.data", unpack=True)
    width = 0.15
    for k, p in enumerate([1, 2, 4, 8, 16]):
        sel = nprocs == p
        plot_perf(
            ax,
            rank[sel] + (k - 2) * width,
            time[sel],
            {"label": f"np = {p}", "width": width},
        )

    ax.set_axisbelow(True)
    ax.grid(True, axis="y")
    ax.set_xticks(range(16))
    ax.set_xlabel("MPI process (rank)")
    ax.set_ylabel("Local computation time (ms)")
    ax.legend()

    fig.savefig("perf.png")

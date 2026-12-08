# /// script
# requires-python = "==3.12.*"
# dependencies = ["matplotlib>=3.9", "numpy>=2.0"]
# ///

import matplotlib.pyplot as plt
import numpy as np


def plot_timing(ax, n, gflops, param_dict):
    out = ax.semilogy(n, gflops, **param_dict)
    return out


if __name__ == "__main__":
    fig, ax = plt.subplots(layout="constrained")

    n, gflops = np.genfromtxt("timing_basic_dgemm.data", usecols=(1, 3), unpack=True)
    plot_timing(ax, n, gflops, {"label": "Naive dgemm", "marker": "+"})

    n, gflops = np.genfromtxt("timing_blocked_dgemm.data", usecols=(1, 3), unpack=True)
    plot_timing(ax, n, gflops, {"label": "Blocked dgemm", "marker": "x"})

    n, gflops = np.genfromtxt("timing_blas_dgemm.data", usecols=(1, 3), unpack=True)
    plot_timing(ax, n, gflops, {"label": "BLAS dgemm", "marker": "*"})

    ax.grid(True, which="both")
    ax.set_xlabel("Matrix size (n)")
    ax.set_ylabel("Performance (GFlops/s)")
    ax.legend()

    fig.savefig("timing.pdf")

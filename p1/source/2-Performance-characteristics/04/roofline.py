# /// script
# requires-python = "==3.12.*"
# dependencies = ["matplotlib>=3.9", "numpy>=2.0"]
# ///

import matplotlib.pyplot as plt
import numpy as np


def plot_roofline(ax, Pmax, bmax, I, param_dict):
    P = np.minimum(bmax * I, Pmax)
    out = ax.loglog(I, P, **param_dict)
    return out


if __name__ == "__main__":
    Pmax = 102.4
    bmax = 52.0
    Imin, Imax = 1.0e-2, 1.0e3

    I = np.geomspace(Imin, Imax, 1000)

    fig, ax = plt.subplots(layout="constrained")
    plot_roofline(ax, Pmax, bmax, I, {"label": "CPU core"})

    ax.grid(True, which="both")
    ax.set_xlim(Imin, Imax)
    ax.set_xlabel("Operational Intensity [Flops/Byte]")
    ax.set_ylabel("Performance [GFlops/s]")
    ax.legend()

    fig.savefig("roofline.pdf")

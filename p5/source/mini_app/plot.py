# /// script
# requires-python = "==3.12.*"
# dependencies = ["matplotlib>=3.9", "numpy>=2.0"]
# ///

from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np


def plot_field(ax, x, y, field, param_dict):
    out = ax.pcolormesh(x, y, field, **param_dict)
    return out


if __name__ == "__main__":
    lines = Path("output.bov").read_text().splitlines()
    header = {k.strip(): v.strip() for k, v in (line.split(":", 1) for line in lines)}
    nx, ny, nz = (int(n) for n in header["DATA_SIZE"].split())
    x0, y0, _ = (float(v) for v in header["BRICK_ORIGIN"].split())
    lx, ly, _ = (float(v) for v in header["BRICK_SIZE"].split())
    byteorder = {"LITTLE": "<", "BIG": ">"}[header["DATA_ENDIAN"]]
    itemtype = {"FLOAT": "f4", "DOUBLE": "f8"}[header["DATA_FORMAT"]]

    data = np.fromfile(header["DATA_FILE"], dtype=byteorder + itemtype)
    field = data.reshape(nz, ny, nx)[0]
    x = np.linspace(x0, x0 + lx, nx)
    y = np.linspace(y0, y0 + ly, ny)

    fig, ax = plt.subplots(layout="constrained")
    mesh = plot_field(ax, x, y, field, {"shading": "nearest"})
    fig.colorbar(mesh, ax=ax)

    ax.set_aspect("equal")
    ax.set_title(f"Time: {header['TIME']}")
    ax.set_xlabel("$x$")
    ax.set_ylabel("$y$")

    fig.savefig("output.png", dpi=300)

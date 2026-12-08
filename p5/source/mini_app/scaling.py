# /// script
# requires-python = ">=3.10"
# dependencies = ["matplotlib>=3.9"]
# ///

# Adapted from Project 3 scaling.py
from pathlib import Path
import math
import statistics
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

folder = Path(__file__).resolve().parent
cpus = [1, 2, 4, 8, 16]
strong_sizes = [64, 128, 256, 512, 1024]
weak_sizes = [64, 128, 256]


def read_results(output_file):
    error_file = output_file.with_suffix(".err")
    if error_file.exists() and error_file.read_text().strip():
        raise RuntimeError(f"Check nonempty error log: {error_file}")

    text = output_file.read_text()
    if "ERROR" in text.upper():
        raise RuntimeError(f"Errors found in {output_file}")
    if "All benchmark runs finished." not in text:
        raise RuntimeError(f"Incomplete benchmark: {output_file}")

    data = {"strong": {}, "weak": {}}
    pending = None
    for line in text.splitlines():
        if line.startswith(("STRONG ", "WEAK ")):
            if pending is not None:
                raise RuntimeError("A benchmark result is missing.")
            kind, *words = line.split()
            values = dict(word.split("=", 1) for word in words)
            kind = kind.lower()
            n = int(values["n"])
            base = int(values.get("base", n))
            p = int(values.get("processes", values.get("threads")))
            repeat = int(values["repeat"])
            sizes = strong_sizes if kind == "strong" else weak_sizes
            if base not in sizes or p not in cpus or repeat not in (1, 2, 3):
                raise RuntimeError(f"Unexpected benchmark label: {line}")
            expected_n = base if kind == "strong" else round(base * math.sqrt(p))
            if n != expected_n:
                raise RuntimeError(f"Incorrect mesh size: {line}")
            pending = kind, base, n, p, repeat

        elif line.startswith("###"):
            if pending is None:
                raise RuntimeError("Found a result without a label.")
            kind, base, n, p, repeat = pending
            values = line.replace("###", "").split(",")
            if len(values) != 6:
                raise RuntimeError(f"Invalid result: {line}")
            if tuple(map(int, values[:3])) != (p, n, 100):
                raise RuntimeError(f"Unexpected run configuration: {line}")
            seconds = float(values[5])
            if not math.isfinite(seconds) or seconds <= 0:
                raise RuntimeError(f"Invalid runtime: {line}")
            samples = data[kind].setdefault((base, p), {})
            if repeat in samples:
                raise RuntimeError(f"Duplicate repetition: {pending}")
            samples[repeat] = seconds
            pending = None

    if pending is not None:
        raise RuntimeError("Last benchmark result is missing.")
    for kind, sizes in (("strong", strong_sizes), ("weak", weak_sizes)):
        for size in sizes:
            for p in cpus:
                if set(data[kind].get((size, p), {})) != {1, 2, 3}:
                    raise RuntimeError(f"Missing runs: {kind}, size={size}, CPUs={p}")
    return data


def make_plot(mpi, omp, kind, sizes, filename):
    fig, ax = plt.subplots(figsize=(8, 5))
    for size in sizes:
        mpi_times = [statistics.median(mpi[kind][(size, p)].values()) for p in cpus]
        omp_times = [statistics.median(omp[kind][(size, p)].values()) for p in cpus]
        label = f"{size} × {size}"
        if kind == "weak":
            label = "Base " + label
        line, = ax.plot(cpus, mpi_times, marker="o", label=f"MPI {label}")
        ax.plot(cpus, omp_times, marker="s", linestyle="--", color=line.get_color(),
                label=f"OpenMP {label}")
    ax.set_xlabel("Number of CPUs (MPI processes / OpenMP threads)")
    ax.set_ylabel("Median time to solution (seconds)")
    ax.set_title(f"{kind.capitalize()} scaling: MPI vs OpenMP")
    ax.set_xscale("log", base=2)
    ax.set_xticks(cpus, labels=cpus)
    ax.set_yscale("log")
    ax.grid(True, which="both", alpha=0.3)
    ax.legend(ncol=2, fontsize=8)
    fig.tight_layout()
    fig.savefig(folder / filename, dpi=300)
    plt.close(fig)


if len(sys.argv) not in (2, 3):
    raise SystemExit("Usage: uv run scaling.py MPI_LOG [OPENMP_LOG]")

mpi = read_results(Path(sys.argv[1]))
omp = read_results(Path(sys.argv[2]) if len(sys.argv) == 3 else folder / "pde_scaling-6736.out")
make_plot(mpi, omp, "strong", strong_sizes, "strong_scaling.png")
make_plot(mpi, omp, "weak", weak_sizes, "weak_scaling.png")
print("Created strong_scaling.png and weak_scaling.png")
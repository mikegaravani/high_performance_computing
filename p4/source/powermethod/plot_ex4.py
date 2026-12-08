# /// script
# requires-python = "==3.12.*"
# dependencies = ["matplotlib>=3.9"]
# ///

from pathlib import Path
import matplotlib.pyplot as plt

folder = Path("results")
ps = [1, 2, 4, 8, 16, 32, 64]


def read(name):
    for line in (folder / name).read_text().splitlines():
        if line.startswith("###"):
            parts = line.replace("###", "").replace(",", "").split()
            return int(parts[1]), float(parts[4])

    raise RuntimeError(f"No timing result in {name}")


def graph(filename, xs, ys, xlabels, xlabel, ylabel):
    fig, ax = plt.subplots(figsize=(7, 4.5))
    ax.plot(xs, ys, "o-")
    ax.set_xticks(xs, xlabels)
    ax.set_xlabel(xlabel)
    ax.set_ylabel(ylabel)
    ax.grid(True, alpha=0.3)
    fig.tight_layout()
    fig.savefig(folder / filename)
    plt.close(fig)


# Strong scaling
strong = [read(f"strong_p{p}.txt")[1] for p in ps]

strong_eff = [
    strong[0] / (p * t) * 100
    for p, t in zip(ps, strong)
]

graph(
    "strong_runtime.png",
    ps, strong, [str(p) for p in ps],
    "MPI processes", "Runtime (s)"
)

graph(
    "strong_efficiency.png",
    ps, strong_eff, [str(p) for p in ps],
    "MPI processes", "Parallel efficiency (%)"
)


# Weak scaling
weak = [read(f"weak_p{p}.txt") for p in ps]

weak_n = [n for n, t in weak]
weak_t = [t for n, t in weak]

weak_eff = [
    weak_t[0] / t * 100 for t in weak_t
]

labels = [
    f"{p}\n{n:,}" for p, n in zip(ps, weak_n)
]

graph(
    "weak_runtime.png",
    ps, weak_t, labels,
    "MPI processes / matrix dimension",
    "Runtime (s)"
)

graph(
    "weak_efficiency.png",
    ps, weak_eff, labels,
    "MPI processes / matrix dimension",
    "Parallel efficiency (%)"
)


# Multiple nodes
multi_nodes = [1, 2, 4]

multi_times = [
    read(f"multi_nodes{k}.txt")[1]
    for k in multi_nodes
]

graph(
    "multinode_runtime.png",
    multi_nodes,
    multi_times,
    [str(k) for k in multi_nodes],
    "Nodes (16 MPI processes total)",
    "Runtime (s)"
)

print("Created five pngs in results/")

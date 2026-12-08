import csv
from pathlib import Path
import matplotlib.pyplot as plt

folder = Path(__file__).parent
with (folder / "results.csv").open() as f:
    rows = list(csv.DictReader(f))

sizes = sorted({int(r["N"]) for r in rows})
threads = sorted({int(r["threads"]) for r in rows})

for metric in ("speedup", "efficiency"):
    fig, axes = plt.subpb == "speedup" else [100 * v / k for v, k in zip(s, t)]
            ax.plot(t, y, "o-", label=f"N = {n:.0e}")

        ideal = threads if metric == "speedup" else [100] * len(threads)
        ax.plot(threads, ideal, "k--", label="Ideal")
        ax.set_xscale("log", base=2)
        ax.set_xticks(threads, [str(t) for t in threads])
        ax.set_xlabel("Number of Threads")
        ax.set_title(f"{metric.title()} - {method.title()}")
        ax.grid(True, alpha=0.4)
        ax.legend(fontsize=8)

    axes[0].set_ylabel("Speedup" if metric == "speedup" else "Parallel Efficiency (%)")
    axes[0].set_ylim(0 if metric == "speedup" else 35,
                     21 if metric == "speedup" else 105)
    fig.tight_layout()
    fig.savefig(folder / f"{metric}.png", dpi=200)
    plt.close(fig)


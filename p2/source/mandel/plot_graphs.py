import pandas as pd
import matplotlib.pyplot as plt

# Load benchmark results
df = pd.read_csv("mandel_results-6100.csv")

seq = df[df["experiment"] == "sequential"].sort_values("size")
omp = df[df["experiment"] == "openmp"].sort_values("threads")

# -----------------------------
# 1. Sequential scaling
# -----------------------------
plt.figure(figsize=(8, 5))

plt.plot(
    seq["size"],
    seq["time_seconds"],
    "o-",
    linewidth=2,
    markersize=7,
    label="Sequential execution"
)

plt.xlabel("Image size (N x N)")
plt.ylabel("Execution time (seconds)")
plt.title("Mandelbrot: Sequential Execution Time")
plt.xticks(seq["size"])
plt.grid(True, alpha=0.3)
plt.legend()
plt.tight_layout()
plt.savefig("sequential_scaling.png", dpi=300)
plt.show()

# -----------------------------
# 2. OpenMP execution time
# -----------------------------
plt.figure(figsize=(8, 5))

plt.plot(
    omp["threads"],
    omp["time_seconds"],
    "o-",
    linewidth=2,
    markersize=7,
    label="OpenMP execution time"
)

plt.xlabel("Number of OpenMP threads")
plt.ylabel("Execution time (seconds)")
plt.title("Mandelbrot: OpenMP Execution Time (4096 x 4096)")
plt.xticks(omp["threads"])
plt.grid(True, alpha=0.3)
plt.legend()
plt.tight_layout()
plt.savefig("openmp_execution_time.png", dpi=300)
plt.show()

# -----------------------------
# 3. OpenMP speedup
# -----------------------------
t1 = omp.loc[omp["threads"] == 1, "time_seconds"].iloc[0]

omp = omp.copy()
omp["speedup"] = t1 / omp["time_seconds"]
omp["efficiency"] = omp["speedup"] / omp["threads"] * 100

plt.figure(figsize=(8, 5))

plt.plot(
    omp["threads"],
    omp["speedup"],
    "o-",
    linewidth=2,
    markersize=7,
    label="Measured speedup"
)

plt.plot(
    omp["threads"],
    omp["threads"],
    "--",
    linewidth=2,
    label="Ideal linear speedup"
)

plt.xlabel("Number of OpenMP threads")
plt.ylabel("Speedup")
plt.title("Mandelbrot: OpenMP Strong Scaling (4096 x 4096)")
plt.xticks(omp["threads"])
plt.grid(True, alpha=0.3)
plt.legend()
plt.tight_layout()
plt.savefig("openmp_speedup.png", dpi=300)
plt.show()

# Print summary
print("\nOpenMP Performance Summary:")
print(
    omp[["threads", "time_seconds", "speedup", "efficiency"]]
    .to_string(index=False, float_format="%.2f")
)

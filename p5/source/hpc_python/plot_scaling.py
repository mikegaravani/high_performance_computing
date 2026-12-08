import numpy as np
import matplotlib.pyplot as plt

data = np.genfromtxt("scaling.csv", delimiter=",", names=True)

for tasks in [50, 100]:
    subset = data[data["tasks"] == tasks]

    plt.plot(subset["workers"], subset["time"],
             marker="o", label=f"{tasks} tasks")

plt.xlabel("Number of workers")
plt.ylabel("Execution time [s]")
plt.title("Parallel Mandelbrot - Strong scaling")
plt.xticks(range(2, 17, 2))
plt.grid(True, alpha=0.3)
plt.legend()
plt.tight_layout()
plt.savefig("mandelbrot_scaling.png")

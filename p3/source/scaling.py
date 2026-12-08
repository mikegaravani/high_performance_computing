# /// script
# dependencies = [
#     "matplotlib",
# ]
# ///

from pathlib import Path
import statistics

import matplotlib
matplotlib.use("Agg")  # Save plots without opening a graphical window.
import matplotlib.pyplot as plt

# Replace this with your actual output filename.
folder = Path(__file__).resolve().parent
output_file = folder / "pde_scaling-6736.out"
error_file = output_file.with_suffix(".err")

threads_list = [1, 2, 4, 8, 16]

# Each dictionary will store the three runtimes for each configuration.
strong = {}
weak = {}

# Check for reported errors before plotting.
if error_file.exists():
    errors = error_file.read_text()
    if errors.strip():
        raise RuntimeError(
            "The .err file is not empty. Check it before plotting."
        )

text = output_file.read_text()

if "ERROR" in text.upper():
    raise RuntimeError("The output contains an error. Check the results.")

if "All benchmark runs finished." not in text:
    raise RuntimeError("The benchmark job did not finish all its runs.")

# Read the output one line at a time.
experiment = None

for line in text.splitlines():

    # Example: STRONG n=64 threads=2 repeat=1
    if line.startswith("STRONG "):
        words = line.split()

        experiment = "strong"
        base = int(words[1].split("=")[1])
        expected_n = base
        expected_threads = int(words[2].split("=")[1])

    # Example: WEAK base=64 n=91 threads=2 repeat=1
    elif line.startswith("WEAK "):
        words = line.split()

        experiment = "weak"
        base = int(words[1].split("=")[1])
        expected_n = int(words[2].split("=")[1])
        expected_threads = int(words[3].split("=")[1])

    # Example: ### 2, 91, 100, 1200, 300, 0.05 ###
    elif line.startswith("###"):
        if experiment is None:
            raise RuntimeError("Found a result without an experiment label.")

        values = line.replace("###", "").split(",")

        threads = int(values[0])
        n = int(values[1])
        time_steps = int(values[2])
        seconds = float(values[5])

        # Make sure the program ran the requested configuration.
        if (threads, n, time_steps) != (
            expected_threads, expected_n, 100
        ):
            raise RuntimeError("A run used an unexpected configuration.")

        if seconds <= 0:
            raise RuntimeError("Found a nonpositive runtime.")

        if experiment == "strong":
            data = strong
        else:
            data = weak

        key = (base, threads)

        if key not in data:
            data[key] = []

        data[key].append(seconds)
        experiment = None


def make_plot(data, sizes, title, filename, weak_scaling=False):
    plt.figure(figsize=(8, 5))

    for size in sizes:
        median_times = []

        for threads in threads_list:
            samples = data.get((size, threads), [])

            if len(samples) != 3:
                raise RuntimeError(
                    f"Expected 3 runs for size={size}, "
                    f"threads={threads}; found {len(samples)}."
                )

            median_times.append(statistics.median(samples))

        if weak_scaling:
            label = f"Base {size} × {size}"
        else:
            label = f"{size} × {size}"

        plt.plot(
            threads_list,
            median_times,
            marker="o",
            label=label
        )

    plt.xlabel("Number of threads")
    plt.ylabel("Median time to solution (seconds)")
    plt.title(title)

    plt.xscale("log", base=2)
    plt.xticks(threads_list, threads_list)
    plt.yscale("log")

    plt.grid(True, which="both", alpha=0.3)
    plt.legend()
    plt.tight_layout()

    plt.savefig(folder / filename, dpi=300)
    plt.close()


make_plot(
    strong,
    [64, 128, 256, 512, 1024],
    "Strong scaling",
    "strong_scaling.png"
)

make_plot(
    weak,
    [64, 128, 256],
    "Weak scaling",
    "weak_scaling.png",
    weak_scaling=True
)

print("Created strong_scaling.png and weak_scaling.png")
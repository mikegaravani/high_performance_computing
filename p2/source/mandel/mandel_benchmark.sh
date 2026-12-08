#!/bin/bash
#SBATCH --job-name=mandel_benchmark
#SBATCH --output=mandel_benchmark-%j.out
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --mem=4G
#SBATCH --time=00:30:00

set -euo pipefail
cd "$SLURM_SUBMIT_DIR"

# Keep original source files and consts.h unchanged.
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT
cp mandel_seq.c mandel_omp.c pngwriter.c pngwriter.h \
   walltime.c walltime.h consts.h Makefile "$WORK_DIR/"
cd "$WORK_DIR"

RESULTS="$SLURM_SUBMIT_DIR/mandel_results-${SLURM_JOB_ID}.csv"
printf 'experiment,size,threads,time_seconds,total_iterations,iterations_per_second,mflops\n' > "$RESULTS"

# Read the program's benchmark values and append one CSV row.
record_result() {
    local experiment="$1" size="$2" threads="$3" log="$4"
    awk -v e="$experiment" -v s="$size" -v p="$threads" '
        /Total time:/ { t=$3 }
        /Total number of iterations:/ { it=$5 }
        /Iterations\/second:/ { ips=$2 }
        /MFlop\/s:/ { mf=$2 }
        END { if(t=="" || it=="" || ips=="" || mf=="") exit 1;
              printf "%s,%s,%s,%s,%s,%s,%s\n", e,s,p,t,it,ips,mf }
    ' "$log" >> "$RESULTS"
}

# Experiment A: sequential image size (one run per size).
for SIZE in 512 1024 2048 4096; do
    sed -i -E \
        -e "s/^#define[[:space:]]+IMAGE_WIDTH[[:space:]]+.*/#define IMAGE_WIDTH $SIZE/" \
        -e "s/^#define[[:space:]]+IMAGE_HEIGHT[[:space:]]+.*/#define IMAGE_HEIGHT $SIZE/" \
        -e 's/^#define[[:space:]]+MAX_ITERS[[:space:]]+.*/#define MAX_ITERS 10000/' \
        consts.h
    make -s clean
    make -s CC=gcc mandel_seq
    echo "==== Sequential: ${SIZE} x ${SIZE} ===="
    srun --ntasks=1 --cpus-per-task=1 \
         --cpu-bind=cores ./mandel_seq | tee result.log
    record_result sequential "$SIZE" 1 result.log
    echo
 done

# Experiment B: same problem size, varying ONLY number of OpenMP threads.
# At this point consts.h already uses 4096 x 4096 and 10000 iterations.
make -s CC=gcc mandel_omp
export OMP_DYNAMIC=false
export OMP_PLACES=cores
export OMP_PROC_BIND=close
for THREADS in 1 2 4 8 16 20; do
    export OMP_NUM_THREADS="$THREADS"
    echo "==== OpenMP: 4096 x 4096, ${THREADS} thread(s) ===="
    srun --ntasks=1 --cpus-per-task="$SLURM_CPUS_PER_TASK" \
        --cpu-bind=cores ./mandel_omp | tee result.log
    record_result openmp 4096 "$THREADS" result.log
    echo
 done

echo "==== All 10 benchmark runs finished ===="
echo "CSV: $RESULTS"

# Generate the required plot if Python and Matplotlib are installed.
# Otherwise the CSV is ready for plotting later on a laptop.
if python3 -c 'import matplotlib' >/dev/null 2>&1; then
    python3 - "$RESULTS" "$SLURM_SUBMIT_DIR/mandel_speedup-${SLURM_JOB_ID}.png" <<'PY'
import csv
import sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

with open(sys.argv[1], newline='') as f:
    data = list(csv.DictReader(f))
rows = sorted((r for r in data if r['experiment'] == 'openmp'),
              key=lambda r: int(r['threads']))
threads = [int(r['threads']) for r in rows]
times = [float(r['time_seconds']) for r in rows]
t1 = times[threads.index(1)]
speedups = [t1 / t for t in times]
plt.plot(threads, speedups, 'o-', label='Measured speedup')
plt.plot(threads, threads, '--', label='Ideal linear speedup')
plt.xticks(threads)
plt.xlabel('OpenMP threads')
plt.ylabel('Speedup relative to one thread')
plt.title('Mandelbrot strong scaling (4096 x 4096)')
plt.grid(True, alpha=0.3)
plt.legend()
plt.tight_layout()
plt.savefig(sys.argv[2], dpi=180)
print('Speedup plot:', sys.argv[2])
PY
else
    echo 'Matplotlib is not installed here; plot the saved CSV separately.'
fi

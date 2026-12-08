#!/bin/bash
#SBATCH --job-name=mandel_run
#SBATCH --output=mandel_run-%j.out
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --time=00:30:00

set -euo pipefail
cd "$SLURM_SUBMIT_DIR"

# Compile both versions
make CC=gcc

# OpenMP settings
export OMP_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export OMP_DYNAMIC=false
export OMP_PLACES=cores
export OMP_PROC_BIND=close

# Sequential execution
echo "==== Sequential Mandelbrot ===="
srun ./mandel_seq

echo ""

# Parallel execution
echo "==== Parallel Mandelbrot: ${OMP_NUM_THREADS} thread(s) ===="
srun ./mandel_omp

echo ""
echo "==== Finished ===="

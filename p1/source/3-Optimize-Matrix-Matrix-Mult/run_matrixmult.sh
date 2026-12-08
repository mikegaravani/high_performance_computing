#!/bin/bash
#SBATCH --job-name=matrixmult      # Job name    (default: sbatch)
#SBATCH --output=matrixmult-%j.out # Output file (default: slurm-%j.out)
#SBATCH --error=matrixmult-%j.err  # Error file  (default: slurm-%j.out)
#SBATCH --ntasks=1                 # Number of tasks
#SBATCH --cpus-per-task=1          # Number of CPUs per task
#SBATCH --time=00:20:00            # Wall clock time limit

module load oneapi/mkl uv
module list

export OMP_NUM_THREADS=1

echo "==== benchmark-naive ======================"
srun ./benchmark-naive | tee timing_basic_dgemm.data
echo
echo "==== benchmark-blas ======================="
srun ./benchmark-blas | tee timing_blas_dgemm.data
echo
echo "==== benchmark-blocked ===================="
srun ./benchmark-blocked | tee timing_blocked_dgemm.data

echo
echo "==== plot results ========================="
uv run timing_plot.py

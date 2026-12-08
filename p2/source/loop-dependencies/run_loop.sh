#!/bin/bash
#SBATCH --job-name=run_loop      # Job name    (default: sbatch)
#SBATCH --output=run_loop-%j.out # Output file (default: slurm-%j.out)
#SBATCH --error=run_loop-%j.err  # Error file  (default: slurm-%j.out)
#SBATCH --ntasks=1                # Number of tasks
#SBATCH --cpus-per-task=4       # Number of CPUs per task
#SBATCH --mem-per-cpu=20G        # Memory per CPU
#SBATCH --time=00:05:00           # Wall clock time limit

set -e
make
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK

./recur_seq

for schedule in static dynamic guided; do
    export OMP_SCHEDULE=$schedule
    echo "Schedule: $schedule"
    ./recur_omp
done
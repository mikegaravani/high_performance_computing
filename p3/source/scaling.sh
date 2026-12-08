#!/bin/bash
#SBATCH --job-name=pde_scaling
#SBATCH --output=pde_scaling-%j.out
#SBATCH --error=pde_scaling-%j.err
#SBATCH --partition=batch
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --exclusive
#SBATCH --time=00:20:00

set -euo pipefail

cd "$SLURM_SUBMIT_DIR"

# OpenMP settings
export OMP_DYNAMIC=false
export OMP_PLACES=cores
export OMP_PROC_BIND=close

# Compile using the Makefile, which must include -fopenmp.
make

# Save the full path to the executable.
PROGRAM="$SLURM_SUBMIT_DIR/main"

# Keep benchmark output.bin/output.bov separate from Task 1.
mkdir "scaling_run_$SLURM_JOB_ID"
cd "scaling_run_$SLURM_JOB_ID"

# Record the compute node used.
hostname

# STRONG SCALING
for N in 64 128 256 512 1024; do
    for THREADS in 1 2 4 8 16; do
        export OMP_NUM_THREADS=$THREADS

        for REPEAT in 1 2 3; do
            echo "STRONG n=$N threads=$THREADS repeat=$REPEAT"

            srun "$PROGRAM" "$N" 100 0.005
        done
    done
done

# WEAK SCALING
for BASE in 64 128 256; do
    for THREADS in 1 2 4 8 16; do
        export OMP_NUM_THREADS=$THREADS

        # n = base * sqrt(number of threads), rounded.
        N=$(awk -v base="$BASE" -v p="$THREADS" \
            'BEGIN {printf "%.0f", base * sqrt(p)}')

        for REPEAT in 1 2 3; do
            echo "WEAK base=$BASE n=$N threads=$THREADS repeat=$REPEAT"

            srun "$PROGRAM" "$N" 100 0.005
        done
    done
done

echo "All benchmark runs finished."
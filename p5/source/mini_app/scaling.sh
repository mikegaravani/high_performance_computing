#!/bin/bash
#SBATCH --job-name=pde_mpi_scaling
#SBATCH --output=pde_mpi_scaling-%j.out
#SBATCH --error=pde_mpi_scaling-%j.err
#SBATCH --partition=batch
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --cpus-per-task=1
#SBATCH --hint=nomultithread
#SBATCH --exclusive
#SBATCH --time=00:30:00

# Adapted from Project 3 scaling.sh
set -euo pipefail
cd "$SLURM_SUBMIT_DIR"
module load mpi/openmpi-x86_64
make
PROGRAM="$SLURM_SUBMIT_DIR/main"
mkdir "scaling_run_$SLURM_JOB_ID"
cd "scaling_run_$SLURM_JOB_ID"
hostname

# STRONG SCALING
for N in 64 128 256 512 1024; do
    for PROCS in 1 2 4 8 16; do
        for REPEAT in 1 2 3; do
            echo "STRONG n=$N processes=$PROCS repeat=$REPEAT"
            srun --exact --nodes=1 --ntasks="$PROCS" --cpus-per-task=1 --hint=nomultithread --mpi=pmix "$PROGRAM" "$N" 100 0.005
        done
    done
done

# WEAK SCALING
for BASE in 64 128 256; do
    for PROCS in 1 2 4 8 16; do
        N=$(awk -v base="$BASE" -v p="$PROCS" \
            'BEGIN {printf "%.0f", base * sqrt(p)}')
        for REPEAT in 1 2 3; do
            echo "WEAK base=$BASE n=$N processes=$PROCS repeat=$REPEAT"
            srun --exact --nodes=1 --ntasks="$PROCS" --cpus-per-task=1 --hint=nomultithread --mpi=pmix "$PROGRAM" "$N" 100 0.005
        done
    done
done

echo "All benchmark runs finished."


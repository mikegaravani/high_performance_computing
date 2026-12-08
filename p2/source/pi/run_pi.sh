#!/bin/bash
#SBATCH --job-name=pi
#SBATCH --output=pi_%j.out
#SBATCH --cpus-per-task=8
#SBATCH --time=00:20:00
#SBATCH --hint=nomultithread
#SBATCH --exclusive

make

export OMP_PLACES=cores
export OMP_PROC_BIND=close
export OMP_DYNAMIC=FALSE

echo "Running on node: $(hostname)"
echo "Allocated nodes: $SLURM_JOB_NODELIST"

for t in 1 2 4 8; do
    export OMP_NUM_THREADS=$t
    echo "Threads: $t"
    ./pi
done
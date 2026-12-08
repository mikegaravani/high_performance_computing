#!/bin/bash
#SBATCH --job-name=dotproduct
#SBATCH --output=slurm_%j.out
#SBATCH --error=slurm_%j.err
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --mem=32G
#SBATCH --time=08:00:00

set -euo pipefail

echo "Running on node: $(hostname)"
echo "Allocated nodes: $SLURM_JOB_NODELIST"
echo "Job ID: $SLURM_JOB_ID"

cd "$SLURM_SUBMIT_DIR"

export OMP_DYNAMIC=FALSE
export OMP_PROC_BIND=close
export OMP_PLACES=cores

JOB_DIR="job_${SLURM_JOB_ID}"
mkdir -p "$JOB_DIR"

CHECKPOINT_FILE="${JOB_DIR}/checkpoints.log"
RESULTS_FILE="${JOB_DIR}/results.csv"

touch "$CHECKPOINT_FILE"
echo "N,threads,time_serial,time_reduction,time_critical" > "$RESULTS_FILE"

sizes=(100000 1000000 10000000 100000000 1000000000)
threads=(1 2 4 8 16 20)

TOTAL_START=$(date +%s)

for N in "${sizes[@]}"
do
    for T in "${threads[@]}"
    do
        export OMP_NUM_THREADS=$T

        echo "Running N=$N with $T threads"
        echo "START N=$N T=$T $(date '+%Y-%m-%d %H:%M:%S')" >> "$CHECKPOINT_FILE"

        START=$(date +%s)

        # Done this way due to a bug where OpenMP threads were all running on a single physical CPU core
        srun --ntasks=1 --cpus-per-task="$SLURM_CPUS_PER_TASK" \
            --cpu-bind=cores ./dotProduct "$N" > "${JOB_DIR}/N${N}_T${T}.txt"

        ELAPSED=$(( $(date +%s) - START ))

        grep "^CSV," "${JOB_DIR}/N${N}_T${T}.txt" | sed 's/^CSV,//' >> "$RESULTS_FILE"

        echo "DONE N=$N T=$T $(date '+%Y-%m-%d %H:%M:%S')" >> "$CHECKPOINT_FILE"
        echo "N=$N T=$T: ${ELAPSED} seconds"
    done
done

TOTAL_ELAPSED=$(( $(date +%s) - TOTAL_START ))

echo "All experiments completed!"
echo "Total execution time: ${TOTAL_ELAPSED} seconds"
echo "Results saved in: $RESULTS_FILE"

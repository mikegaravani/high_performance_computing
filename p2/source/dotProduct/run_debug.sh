#!/bin/bash
#SBATCH --job-name=dotproduct_debug
#SBATCH --output=slurm_%j.out
#SBATCH --error=slurm_%j.err
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --mem=32G
#SBATCH --time=01:00:00


# PLEASE NOTE: THIS SCRIPT WAS CREATED WITH THE ONLY PURPOSE
# OF HELPING ME DEBUG. IT IS NOT NEEDED FOR RUNNING THE JOB.
# I AM KEEPING IT FOR COMPLETENESS.

set -euo pipefail

cd "$SLURM_SUBMIT_DIR"

# ========================================
# OpenMP configuration
# ========================================

export OMP_DYNAMIC=FALSE
export OMP_PROC_BIND=close
export OMP_PLACES=cores

# Show OpenMP configuration and affinity
export OMP_DISPLAY_ENV=VERBOSE
export OMP_DISPLAY_AFFINITY=TRUE

# ========================================
# Results directory
# ========================================

JOB_DIR="job_${SLURM_JOB_ID}"
mkdir -p "$JOB_DIR"

CHECKPOINT_FILE="${JOB_DIR}/checkpoints.log"
RESULTS_FILE="${JOB_DIR}/results.csv"
DEBUG_FILE="${JOB_DIR}/system_info.txt"

touch "$CHECKPOINT_FILE"

echo "N,threads,time_serial,time_reduction,time_critical" \
    > "$RESULTS_FILE"

# ========================================
# System diagnostics
# ========================================

{
    echo "===================================="
    echo "JOB INFORMATION"
    echo "===================================="

    echo "Job ID: $SLURM_JOB_ID"
    echo "Hostname: $(hostname)"
    echo "Node list: $SLURM_JOB_NODELIST"
    echo "Allocated CPUs: $SLURM_CPUS_PER_TASK"
    echo "Memory request: 32G"
    echo

    echo "===================================="
    echo "CPU TOPOLOGY"
    echo "===================================="

    lscpu
    echo

    echo "CPU / CORE / SOCKET / NUMA MAPPING:"
    lscpu -e=CPU,CORE,SOCKET,NODE
    echo

    echo "===================================="
    echo "NUMA INFORMATION"
    echo "===================================="

    if command -v numactl >/dev/null 2>&1; then
        numactl --hardware
    else
        echo "numactl not installed"
    fi
    echo

    echo "===================================="
    echo "SLURM ALLOCATION"
    echo "===================================="

    scontrol show job "$SLURM_JOB_ID"
    echo

    echo "===================================="
    echo "BATCH SHELL CPU AFFINITY"
    echo "===================================="

    taskset -pc $$
    grep Cpus_allowed_list /proc/self/status
    echo

    echo "===================================="
    echo "SRUN STEP CPU AFFINITY"
    echo "===================================="

    srun --ntasks=1 \
     --cpus-per-task="$SLURM_CPUS_PER_TASK" \
     --cpu-bind=verbose,cores bash -c '
        echo "Step hostname: $(hostname)"
        echo "Step PID: $$"
        taskset -pc $$
        grep Cpus_allowed_list /proc/self/status
    '
    echo

} > "$DEBUG_FILE" 2>&1

# ========================================
# Benchmark configuration
# ========================================

sizes=(100000 1000000 10000000 100000000)
threads=(1 2 4)

TOTAL_START=$(date +%s)

# ========================================
# Execute benchmarks
# ========================================

for N in "${sizes[@]}"
do
    for T in "${threads[@]}"
    do
        export OMP_NUM_THREADS=$T

        echo "===================================="
        echo "Running N=$N with T=$T"
        echo "===================================="

        echo "START N=$N T=$T $(date)" \
            >> "$CHECKPOINT_FILE"

        START=$(date +%s)

        OUTPUT_FILE="${JOB_DIR}/N${N}_T${T}.txt"
        AFFINITY_FILE="${JOB_DIR}/N${N}_T${T}_debug.txt"

        # Run with CPU binding diagnostics.
        # Stdout: benchmark results
        # Stderr: OpenMP and Slurm diagnostics

        srun --ntasks=1 \
            --cpus-per-task="$SLURM_CPUS_PER_TASK" \
            --cpu-bind=verbose,cores \
            ./dotProduct "$N" \
            > "$OUTPUT_FILE" \
            2> "$AFFINITY_FILE"

        ELAPSED=$(( $(date +%s) - START ))

        # Save benchmark timing results
        if ! grep "^CSV," "$OUTPUT_FILE" \
            | sed 's/^CSV,//' >> "$RESULTS_FILE"; then

            echo "ERROR: Missing CSV output for N=$N T=$T"
            exit 1
        fi

        echo "DONE N=$N T=$T $(date)" \
            >> "$CHECKPOINT_FILE"

        echo "N=$N T=$T: ${ELAPSED} seconds"

        # Print relevant affinity information
        echo "OpenMP / Slurm affinity diagnostics:"

        grep -E \
            "affinity|Affinity|bind|Bind" \
            "$AFFINITY_FILE" \
            | head -n 20 || true

        echo

    done
done

TOTAL_ELAPSED=$(( $(date +%s) - TOTAL_START ))

echo "===================================="
echo "ALL EXPERIMENTS COMPLETED"
echo "===================================="

echo "Total execution time: ${TOTAL_ELAPSED} seconds"
echo "Results: $RESULTS_FILE"
echo "System info: $DEBUG_FILE"

# ========================================
# Accounting information
# ========================================

echo
echo "SLURM ACCOUNTING:"
sacct -j "$SLURM_JOB_ID" \
    --format=JobID,JobName,AllocCPUS,ReqMem,MaxRSS,State \
    || true

echo "Done."

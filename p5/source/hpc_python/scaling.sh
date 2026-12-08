#!/bin/bash
#SBATCH --job-name=mandelbrot_scaling
#SBATCH --nodes=1
#SBATCH --ntasks=17
#SBATCH --time=01:00:00
#SBATCH --output=mandelbrot_scaling_%j.out

set -euo pipefail

module load mpi/openmpi-x86_64
export MPI4PY_RC_THREAD_LEVEL=single
export MPLBACKEND=Agg

mkdir -p logs

echo "tasks,workers,processes,time" > scaling.csv

for tasks in 50 100; do
    for workers in $(seq 2 16); do

        processes=$((workers + 1))

        echo "Running $tasks tasks with $workers workers"

        logfile="logs/tasks_${tasks}_workers_${workers}.log"

        mpirun -np "$processes" .venv/bin/python -m mpi4py \
            manager_worker.py 4001 4001 "$tasks" | tee "$logfile"

        runtime=$(awk '/^Run took / {print $3}' "$logfile")

        test -n "$runtime"

        echo "$tasks,$workers,$processes,$runtime" >> scaling.csv

    done
done

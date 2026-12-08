#!/bin/bash
#SBATCH --job-name=mandel_perf      # Job name    (default: sbatch)
#SBATCH --output=mandel_perf-%j.out # Output file (default: slurm-%j.out)
#SBATCH --error=mandel_perf-%j.err  # Error file  (default: slurm-%j.out)
#SBATCH --nodes=1                   # Number of nodes
#SBATCH --ntasks=16                 # Number of tasks
#SBATCH --ntasks-per-node=16        # Number of tasks per node
#SBATCH --cpus-per-task=1           # Number of CPUs per task
#SBATCH --hint=nomultithread        # One task per physical core
#SBATCH --time=00:20:00             # Wall clock time limit
#SBATCH --exclude=node[17-19]       # Only the 16 identical CPU nodes

module load mpi/openmpi-x86_64

rm -f perf.data
for np in 1 2 4 8 16
do
    echo "Computing Mandelbrot set with $np processes..."
    mpirun --bind-to core -np $np ./mandel_mpi > tmp.txt

    for ((i = 0; i < np; i++))
    do
        t=$(grep "\[Process $i\] Total time" tmp.txt | cut -d ":" -f2 | cut -d " " -f2)
        printf "%d %d %s\n" $np $i $t >> perf.data
    done
    rm tmp.txt
done

echo "Done."

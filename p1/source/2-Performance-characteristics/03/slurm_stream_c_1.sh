#!/bin/bash
#SBATCH --job-name=slurm_stream_c_1      # Job name    (default: sbatch)
#SBATCH --output=slurm_stream_c_1-%j.out # Output file (default: slurm-%j.out)
#SBATCH --error=slurm_stream_c_1-%j.err  # Error file  (default: slurm-%j.out)
#SBATCH --ntasks=1                       # Number of tasks
#SBATCH --cpus-per-task=1                # Number of CPUs per task
#SBATCH --mem-per-cpu=2G                 # Memory per CPU
#SBATCH --time=00:05:00                  # Wall clock time limit

module list

lscpu | grep "Model name"

make clean
make
srun ./stream_c_1

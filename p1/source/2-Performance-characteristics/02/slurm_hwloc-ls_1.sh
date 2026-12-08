#!/bin/bash
#SBATCH --job-name=slurm_hwloc-ls_1      # Job name    (default: sbatch)
#SBATCH --output=slurm_hwloc-ls_1-%j.out # Output file (default: slurm-%j.out)
#SBATCH --error=slurm_hwloc-ls_1-%j.err  # Error file  (default: slurm-%j.out)
#SBATCH --ntasks=1                       # Number of tasks
#SBATCH --cpus-per-task=1                # Number of CPUs per task
#SBATCH --time=00:01:00                  # Wall clock time limit

module load hwloc
module list

lscpu

hwloc-ls --whole-system --no-io
hwloc-ls --whole-system --no-io -f --of svg EPYC_9555P.svg

#!/bin/bash
#SBATCH --job-name=power4
#SBATCH --output=power4-%j.out
#SBATCH --error=power4-%j.err
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --ntasks-per-node=16
#SBATCH --cpus-per-task=1
#SBATCH --hint=nomultithread
#SBATCH --mem=0
#SBATCH --time=04:00:00

set -euo pipefail

module load mpi/openmpi-x86_64
mkdir -p results

mode="${1:?Specify check, strong, weak, or multi}"

case "$mode" in

  check)
    for p in 1 4; do
      for test in 1 2 3; do
        mpirun --oversubscribe --bind-to none -np "$p" \
          ./powermethod_rows "$test" 37 3000 1e-7 \
          > "results/check_case${test}_p${p}.txt"
      done
    done
    ;;

  strong)
    for p in 1 2 4 8 16 32 64; do
      mpirun --oversubscribe --bind-to none -np "$p" \
        ./powermethod_rows 3 10000 300 -1e-6 \
        > "results/strong_p${p}.txt"
    done
    ;;

  weak)
    for p in 1 2 4 8 16 32 64; do
      case "$p" in
         1) n=10000 ;;
         2) n=14142 ;;
         4) n=20000 ;;
         8) n=28284 ;;
        16) n=40000 ;;
        32) n=56569 ;;
        64) n=80000 ;;
      esac

      mpirun --oversubscribe --bind-to none -np "$p" \
        ./powermethod_rows 3 "$n" 300 -1e-6 \
        > "results/weak_p${p}.txt"
    done
    ;;

  multi)
    nodes="$SLURM_JOB_NUM_NODES"

    srun hostname | sort | uniq -c \
      > "results/hosts_nodes${nodes}.txt"

    mpirun --bind-to none -np 16 \
      ./powermethod_rows 3 10000 300 -1e-6 \
      > "results/multi_nodes${nodes}.txt"
    ;;

  *)
    echo "Use: check, strong, weak, or multi"
    exit 1
    ;;
esac

echo "$mode completed"

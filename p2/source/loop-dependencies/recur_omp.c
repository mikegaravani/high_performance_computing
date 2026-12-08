#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include "walltime.h"

int main(int argc, char *argv[]) {
  int N = 2000000000;
  double up = 1.00000001;
  double Sn = 1.00000001;
  int n;

  /* allocate memory for the recursion */
  double *opt = (double *)malloc((N + 1) * sizeof(double));
  if (opt == NULL) {
    perror("failed to allocate problem size");
    exit(EXIT_FAILURE);
  }

  double time_start = walltime();
  const int BLOCK_SIZE = 16384;
  const double Sn0 = Sn;

  #pragma omp parallel for schedule(runtime) firstprivate(Sn0) lastprivate(Sn)
  for (int b = 0; b <= N / BLOCK_SIZE; ++b) {
      int start = b * BLOCK_SIZE;
      int end = start + BLOCK_SIZE;
      if (end > N + 1) end = N + 1;

      Sn = Sn0 * pow(up, (double)start);

      for (int i = start; i < end; ++i) {
          opt[i] = Sn;
          Sn *= up;
      }
  }

  printf("Parallel RunTime  :  %f seconds\n", walltime() - time_start);
  printf("Final Result Sn   :  %.17g \n", Sn);

  double temp = 0.0;
  for (n = 0; n <= N; ++n) {
    temp += opt[n] * opt[n];
  }
  printf("Result ||opt||^2_2 :  %f\n", temp / (double)N);
  printf("\n");

  return 0;
}

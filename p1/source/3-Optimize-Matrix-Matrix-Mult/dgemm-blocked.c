// I found the block size of 32 to be the best performing.
#define BLOCK_SIZE 32

const char *dgemm_desc = "Blocked dgemm";

void square_dgemm(int n, double *A, double *B, double *C) {
  for (int jj = 0; jj < n; jj += BLOCK_SIZE) {
    int j_end = jj + BLOCK_SIZE < n ? jj + BLOCK_SIZE : n;

    for (int ii = 0; ii < n; ii += BLOCK_SIZE) {
      int i_end = ii + BLOCK_SIZE < n ? ii + BLOCK_SIZE : n;

      for (int kk = 0; kk < n; kk += BLOCK_SIZE) {
        int k_end = kk + BLOCK_SIZE < n ? kk + BLOCK_SIZE : n;
        int j;

        for (j = jj; j + 3 < j_end; j += 4) {
          for (int k = kk; k < k_end; ++k) {
            double b0 = B[k + (j + 0) * n];
            double b1 = B[k + (j + 1) * n];
            double b2 = B[k + (j + 2) * n];
            double b3 = B[k + (j + 3) * n];

#pragma GCC ivdep
            for (int i = ii; i < i_end; ++i) {
              double a = A[i + k * n];
              C[i + (j + 0) * n] += a * b0;
              C[i + (j + 1) * n] += a * b1;
              C[i + (j + 2) * n] += a * b2;
              C[i + (j + 3) * n] += a * b3;
            }
          }
        }

        for (; j < j_end; ++j) {
          for (int k = kk; k < k_end; ++k) {
            double b = B[k + j * n];
#pragma GCC ivdep
            for (int i = ii; i < i_end; ++i) {
              C[i + j * n] += A[i + k * n] * b;
            }
          }
        }
      }
    }
  }
}

#include <omp.h>
#include "walltime.h"
#include <iostream>
#include <math.h>
#include <stdio.h>
#include <unistd.h>

#define NUM_ITERATIONS 100

// Example benchmarks
// 0.008s ~0.8MB
// #define N 100000
// 0.1s ~8MB
// #define N 1000000
// 1.1s ~80MB
// #define N 10000000
// 13s ~800MB
// #define N 100000000
// 127s 16GB
//#define N 1000000000
#define EPSILON 0.1

using namespace std;

int main(int argc, char* argv[]) {

  if (argc < 2) {
    cout << "Usage: ./dotProduct N" << endl;
    return 1;
  }

  long long N = atoll(argv[1]);

  double time_serial, time_start = 0.0;
  double *a, *b;

  // Allocate memory for the vectors as 1-D arrays
  a = new double[N];
  b = new double[N];

  // Initialize the vectors with some values
  for (long long i = 0; i < N; i++) {
    a[i] = i;
    b[i] = i / 10.0;
  }

  long double alpha = 0.0;

  // serial execution
  // Note that we do extra iterations to reduce relative timing overhead
  time_start = wall_time();
  for (int iterations = 0; iterations < NUM_ITERATIONS; iterations++) {
    alpha = 0.0;
    for (long long i = 0; i < N; i++) {
      alpha += a[i] * b[i];
    }
  }
  time_serial = wall_time() - time_start;
  cout << "Serial execution time = " << time_serial << " sec" << endl;

  double time_red = 0;
  double time_critical = 0;

  // Parallel dot product using reduction pragma
  long double alpha_parallel = 0.0;

  time_start = wall_time();

  for (int iterations = 0; iterations < NUM_ITERATIONS; iterations++) {
      alpha_parallel = 0.0;

      #pragma omp parallel for reduction(+:alpha_parallel)
      for (long long i = 0; i < N; i++) {
          alpha_parallel += a[i] * b[i];
      }
  }

  time_red = wall_time() - time_start;

  // Parallel dot product using critical pragma
  long double alpha_critical = 0.0;

  time_start = wall_time();

  for (int iterations = 0; iterations < NUM_ITERATIONS; iterations++) {
    alpha_critical = 0.0;

    #pragma omp parallel default(none) shared(a, b, N, alpha_critical)
    {
      long double alpha_pre = 0.0;

      #pragma omp for
      for (long long i = 0; i < N; i++) {
        alpha_pre += a[i] * b[i];
      }

      #pragma omp critical
      {
        alpha_critical += alpha_pre;
      }
    }
  }

  time_critical = wall_time() - time_start;

if (fabs(alpha_parallel - alpha) / fmax(fabs(alpha), 1.0L) > EPSILON ||
  fabs(alpha_critical - alpha) / fmax(fabs(alpha), 1.0L) > EPSILON) {
  cerr << "Incorrect parallel result!" << endl;
  exit(1);
}

  cout << "Serial result = " << alpha << endl;
  cout << "Reduction result = " << alpha_parallel << endl;
  cout << "Critical result = " << alpha_critical << endl;
  
  cout << "Parallel dot product = " << alpha_parallel
    << " time using reduction method = " << time_red
    << " sec, time using critical method " << time_critical << " sec"
    << endl;

  cout << "CSV," << N << "," << omp_get_max_threads() << ","
    << time_serial << "," << time_red << ","
    << time_critical << endl;

  // De-allocate memory
  delete[] a;
  delete[] b;

  return 0;
}

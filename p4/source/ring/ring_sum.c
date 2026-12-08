#include <mpi.h> // MPI
#include <stdio.h>

int main(int argc, char *argv[]) {

  // Initialize MPI, get size and rank
  int size, rank;
  MPI_Init(&argc, &argv);
  MPI_Comm_size(MPI_COMM_WORLD, &size);
  MPI_Comm_rank(MPI_COMM_WORLD, &rank);

  // IMPLEMENT: Ring sum algorithm
  const int next = (rank + 1) % size;
  const int previous = (rank + size - 1) % size;
  const int tag = 0;
  int outgoing = rank;
  int incoming;
  int sum = 0; // initialize sum

  for (int step = 0; step < size; ++step) {
    MPI_Sendrecv(&outgoing, 1, MPI_INT, next, tag, &incoming, 1, MPI_INT, previous, tag, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
    sum += incoming;
    outgoing = incoming; // Forward the received rank ID in the next round.
  }

  printf("Process %i: Sum = %i\n", rank, sum);

  // Finalize MPI
  MPI_Finalize();

  return 0;
}

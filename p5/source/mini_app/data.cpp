#include "data.h"

#include <iostream>
#include <cmath>

#include <algorithm>

namespace data {

// fields that hold the solution
Field y_new;
Field y_old;

// fields that hold the boundary points
Field bndN;
Field bndE;
Field bndS;
Field bndW;

// buffers used during boundary halo communication
Field buffN;
Field buffE;
Field buffS;
Field buffW;

// global domain and local sub-domain
Discretization options;
SubDomain domain;

void SubDomain::init(int mpi_rank, int mpi_size, Discretization& discretization)
{
  // Determine the number of sub-domains in each dimension
  int dims[2] = {0, 0};
  MPI_Dims_create(mpi_size, 2, dims);

  ndomy = dims[0];
  ndomx = dims[1];

  // Create a 2D non-periodic Cartesian topology
  int periods[2] = {0, 0};
  MPI_Cart_create(MPI_COMM_WORLD, 2, dims, periods, 0, &comm_cart);

  // Retrieve coordinates of the rank
  int coords[2];
  MPI_Cart_coords(comm_cart, mpi_rank, 2, coords);

  domy = coords[0] + 1;
  domx = coords[1] + 1;

  // Set neighbours in all four directions
  MPI_Cart_shift(comm_cart, 0, 1, &neighbour_south, &neighbour_north);
  MPI_Cart_shift(comm_cart, 1, 1, &neighbour_west, &neighbour_east);

  // Compute local grid dimensions
  int basex = discretization.nx / ndomx;
  int basey = discretization.nx / ndomy;

  int remx = discretization.nx % ndomx;
  int remy = discretization.nx % ndomy;

  nx = basex + (domx <= remx ? 1 : 0);
  ny = basey + (domy <= remy ? 1 : 0);

  // Get bounding box
  startx = (domx - 1) * basex + std::min(domx - 1, remx) + 1;
  starty = (domy - 1) * basey + std::min(domy - 1, remy) + 1;

  endx = startx + nx - 1;
  endy = starty + ny - 1;

  // Get total number of grid points in this sub-domain
  N = nx * ny;

  rank = mpi_rank;
  size = mpi_size;
}

// print domain decomposition information to stdout
void SubDomain::print()
{
  for (int irank = 0; irank < size; irank++) {
    if (irank == rank) {
      std::cout << "rank " << rank << " / " << size << " : (" << domx << ", " << domy << ")"
                << " neigh N:S " << neighbour_north << ":" << neighbour_south << " neigh E:W "
                << neighbour_east << ":" << neighbour_west << " local dims " << nx << " x " << ny
                << std::endl;
    }
    MPI_Barrier(MPI_COMM_WORLD);
  }
}

}  // namespace data

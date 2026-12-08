//******************************************
// operators.cpp
// based on min-app code written by Oliver Fuhrer, MeteoSwiss
// modified by Ben Cumming, CSCS
// *****************************************

// Description: Contains simple operators which can be used on 2/3d-meshes

#include "data.h"
#include "operators.h"
#include "stats.h"

namespace operators {

// compute the diffusion-reaction stencils
// s_old is the population concentration at time step k-1, s_new at k,
// and f is the residual (see Eq. (7) in Project 3).
void diffusion(data::Field const& s_old, data::Field const& s_new, data::Field& f)
{
  using data::domain;
  using data::options;

  using data::bndE;
  using data::bndN;
  using data::bndS;
  using data::bndW;

  using data::buffE;
  using data::buffN;
  using data::buffS;
  using data::buffW;

  double alpha = options.alpha;
  double beta = options.beta;

  int nx = domain.nx;
  int ny = domain.ny;
  int iend = nx - 1;
  int jend = ny - 1;

  // Pack north and south boundaries
  for (int i = 0; i < nx; i++) {
    buffN[i] = s_new(i, ny - 1);
    buffS[i] = s_new(i, 0);
  }

  // Pack east and west boundaries
  for (int j = 0; j < ny; j++) {
    buffE[j] = s_new(nx - 1, j);
    buffW[j] = s_new(0, j);
  }

  MPI_Request requests[8];

  // Receive ghost cells
  MPI_Irecv(bndN.data(), nx, MPI_DOUBLE, domain.neighbour_north,
            1, domain.comm_cart, &requests[0]);

  MPI_Irecv(bndS.data(), nx, MPI_DOUBLE, domain.neighbour_south,
            0, domain.comm_cart, &requests[1]);

  MPI_Irecv(bndE.data(), ny, MPI_DOUBLE, domain.neighbour_east,
            3, domain.comm_cart, &requests[2]);

  MPI_Irecv(bndW.data(), ny, MPI_DOUBLE, domain.neighbour_west,
            2, domain.comm_cart, &requests[3]);

  // Send boundary values
  MPI_Isend(buffN.data(), nx, MPI_DOUBLE, domain.neighbour_north,
            0, domain.comm_cart, &requests[4]);

  MPI_Isend(buffS.data(), nx, MPI_DOUBLE, domain.neighbour_south,
            1, domain.comm_cart, &requests[5]);

  MPI_Isend(buffE.data(), ny, MPI_DOUBLE, domain.neighbour_east,
            2, domain.comm_cart, &requests[6]);

  MPI_Isend(buffW.data(), ny, MPI_DOUBLE, domain.neighbour_west,
            3, domain.comm_cart, &requests[7]);

  // the interior grid points
  for (int j = 1; j < jend; j++) {
    for (int i = 1; i < iend; i++) {
      f(i, j) = -(4. + alpha) * s_new(i, j)          // central point
                + s_new(i - 1, j) + s_new(i + 1, j)  // east and west
                + s_new(i, j - 1) + s_new(i, j + 1)  // north and south
                + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }
  }

  // Wait for ghost cell exchange to complete
  MPI_Waitall(8, requests, MPI_STATUSES_IGNORE);

  // Handle subdomains with only one row or column
  if (nx == 1 || ny == 1) {
    for (int j = 0; j < ny; j++) {
      for (int i = 0; i < nx; i++) {
        double west  = (i == 0) ? bndW[j] : s_new(i - 1, j);
        double east  = (i == nx - 1) ? bndE[j] : s_new(i + 1, j);
        double south = (j == 0) ? bndS[i] : s_new(i, j - 1);
        double north = (j == ny - 1) ? bndN[i] : s_new(i, j + 1);

        f(i, j) = -(4. + alpha) * s_new(i, j)
                  + west + east + south + north
                  + alpha * s_old(i, j)
                  + beta * s_new(i, j) * (1.0 - s_new(i, j));
      }
    }

    stats::flops_diff += 11ULL * nx * ny;
    return;
  }

  // east boundary
  {
    int i = nx - 1;
    for (int j = 1; j < jend; j++) {
      f(i, j) = -(4. + alpha) * s_new(i, j) + s_new(i - 1, j) + bndE[j] + s_new(i, j - 1) +
                s_new(i, j + 1) + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }
  }

  // west boundary
  {
    int i = 0;
    for (int j = 1; j < jend; j++) {
      f(i, j) = -(4. + alpha) * s_new(i, j) + bndW[j] + s_new(i + 1, j) + s_new(i, j - 1) +
                s_new(i, j + 1) + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }
  }

  // north boundary (plus NE and NW corners)
  {
    int j = ny - 1;

    {
      int i = 0;  // NW corner
      f(i, j) = -(4. + alpha) * s_new(i, j) + bndW[j] + s_new(i + 1, j) + s_new(i, j - 1) +
                bndN[i] + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }

    // north boundary
    for (int i = 1; i < iend; i++) {
      f(i, j) = -(4. + alpha) * s_new(i, j) + s_new(i - 1, j) + s_new(i + 1, j) + s_new(i, j - 1) +
                bndN[i] + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }

    {
      int i = nx - 1;  // NE corner
      f(i, j) = -(4. + alpha) * s_new(i, j) + s_new(i - 1, j) + bndE[j] + s_new(i, j - 1) +
                bndN[i] + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }
  }

  // south boundary (plus SW and SE corners)
  {
    int j = 0;
    {
      int i = 0;  // SW corner
      f(i, j) = -(4. + alpha) * s_new(i, j) + bndW[j] + s_new(i + 1, j) + bndS[i] +
                s_new(i, j + 1) + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }

    // south boundary
    for (int i = 1; i < iend; i++) {
      f(i, j) = -(4. + alpha) * s_new(i, j) + s_new(i - 1, j) + s_new(i + 1, j) + bndS[i] +
                s_new(i, j + 1) + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }

    {
      int i = nx - 1;  // SE corner
      f(i, j) = -(4. + alpha) * s_new(i, j) + s_new(i - 1, j) + bndE[j] + bndS[i] +
                s_new(i, j + 1) + alpha * s_old(i, j) + beta * s_new(i, j) * (1.0 - s_new(i, j));
    }
  }

  // Accumulate the flop counts
  // 12 ops per interior point, 11 per boundary point
  stats::flops_diff += 12 * (nx - 2) * (ny - 2)  // interior points
                       + 11 * (nx - 2 + ny - 2)  // NESW boundary points
                       + 11 * 4;                 // corner points
}

}  // namespace operators

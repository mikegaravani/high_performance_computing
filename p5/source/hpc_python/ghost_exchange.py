from mpi4py import MPI

comm = MPI.COMM_WORLD
size = comm.Get_size()

# Create a 2D periodic Cartesian topology
dims = MPI.Compute_dims(size, 2)
cart = comm.Create_cart(dims, periods=[True, True], reorder=False)

rank = cart.Get_rank()
coords = cart.Get_coords(rank)

# Determine neighbors
west, east = cart.Shift(0, 1)
south, north = cart.Shift(1, 1)

# Output topology
print(f"Rank {rank}, coords {coords}: "
      f"E={east}, W={west}, N={north}, S={south}", flush=True)

# Exchange ranks with neighbors
recv_west = cart.sendrecv(rank, dest=east, source=west)
recv_east = cart.sendrecv(rank, dest=west, source=east)
recv_south = cart.sendrecv(rank, dest=north, source=south)
recv_north = cart.sendrecv(rank, dest=south, source=north)

# Output received ranks
print(f"Rank {rank} received: "
      f"E={recv_east}, W={recv_west}, "
      f"N={recv_north}, S={recv_south}", flush=True)

# Verify correctness
assert recv_west == west
assert recv_east == east
assert recv_south == south
assert recv_north == north

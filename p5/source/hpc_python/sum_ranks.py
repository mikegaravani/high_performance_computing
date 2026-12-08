from mpi4py import MPI
import numpy as np

comm = MPI.COMM_WORLD
size = comm.Get_size()
rank = comm.Get_rank()

# Pickle-based communication
sum_pickle = comm.reduce(rank, op=MPI.SUM, root=0)

# Direct array communication
sendbuf = np.array([rank], dtype=np.int64)
recvbuf = np.zeros(1, dtype=np.int64)

comm.Reduce(sendbuf, recvbuf, op=MPI.SUM, root=0)

# Print results
if rank == 0:
    print(f"Number of processes: {size}")
    print(f"Sum using reduce(): {sum_pickle}")
    print(f"Sum using Reduce(): {recvbuf[0]}")

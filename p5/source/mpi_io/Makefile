CC     = mpicc
CFLAGS = -Wall

mpi_io: mpi_io.c
	$(CC) $(CFLAGS) $< -o $@

.PHONY: clean
clean:
	$(RM) mpi_io output.bin output.bov

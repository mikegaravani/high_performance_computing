CC     = mpicc
CFLAGS = -O3
LDLIBS = -lpng

.PHONY: all
all: mandel_mpi

mandel_mpi: mandel_mpi.c pngwriter.c
	$(CC) $(CFLAGS) -o $@ $^ $(LDLIBS)

.PHONY: clean
clean:
	$(RM) mandel_mpi

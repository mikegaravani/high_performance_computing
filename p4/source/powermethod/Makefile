CC     = mpicc
CFLAGS = -O3 # Useful flags for debugging -Wall -g -fsanitize=address
LDLIBS = -lm

.PHONY: all
all: powermethod_rows

powermethod_rows: powermethod_rows.o walltime.o
	$(CC) $(CFLAGS) -o $@ $^ $(LDLIBS)

powermethod_rows.o: powermethod_rows.c
	$(CC) -c $(CFLAGS) $<

walltime.o: walltime.c walltime.h
	$(CC) -c $(CFLAGS) $<

.PHONY: clean
clean:
	$(RM) *.o powermethod_rows

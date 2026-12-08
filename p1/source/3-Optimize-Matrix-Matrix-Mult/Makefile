# Configuration ################################################################

CC = gcc                         # compiler (& linker)
OPT = -O3 -march=native \
      -funroll-loops    \
      -ftree-vectorize           # optimization flags (you may add more)
CFLAGS = -Wall -std=gnu99 $(OPT) # standard compiler flags

# BLAS: Intel oneAPI MKL (module load oneapi/mkl). See the Link Line Advisor
# https://www.intel.com/content/www/us/en/developer/tools/oneapi/onemkl-link-line-advisor.html
CFLAGS += -I${MKLROOT}/include   # more header files
LDLIBS = -L${MKLROOT}/lib \
         -lmkl_intel_lp64 \
         -lmkl_sequential \
         -lmkl_core       \
         -lpthread -lm -ldl      # linker options

################################################################################

targets = benchmark-naive benchmark-blocked benchmark-blas
objects = benchmark.o dgemm-naive.o dgemm-blocked.o dgemm-blas.o
results = timing_basic_dgemm.data   \
          timing_blas_dgemm.data    \
          timing_blocked_dgemm.data \
          timing.pdf

.PHONY: default
default: all

.PHONY: all
all: $(targets)

benchmark-naive: benchmark.o dgemm-naive.o 
	$(CC) -o $@ $^ $(LDLIBS)
benchmark-blocked: benchmark.o dgemm-blocked.o
	$(CC) -o $@ $^ $(LDLIBS)
benchmark-blas: benchmark.o dgemm-blas.o
	$(CC) -o $@ $^ $(LDLIBS)

%.o: %.c
	$(CC) -c $(CFLAGS) $<

.PHONY: clean
clean:
	$(RM) $(targets) $(objects)

.PHONY: cleanall
cleanall: clean
	$(RM) $(results)

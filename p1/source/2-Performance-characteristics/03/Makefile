CC = gcc
CFLAGS = -O3 -march=native -DSTREAM_TYPE=double -DNTIMES=20

# Each array must be at least four times the size of the last cache level.
STREAM_ARRAY_SIZE = 20000000

all: stream_c_1

stream_c_1: stream.c
	@test -n "${STREAM_ARRAY_SIZE}" || { echo "STREAM_ARRAY_SIZE is not set in the Makefile"; exit 1; }
	${CC} ${CFLAGS} -DSTREAM_ARRAY_SIZE=${STREAM_ARRAY_SIZE} stream.c -o stream_c_1

.PHONY: clean
clean:
	rm -f stream_c_1

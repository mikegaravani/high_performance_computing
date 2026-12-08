.PHONY: all
all: hello_worldcpp

hello_worldcpp: hello_world.cpp
	${CXX} -o $@ $<

.PHONY: clean
clean:
	${RM} hello_worldcpp slurm*.out slurm*.err

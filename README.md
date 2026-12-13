# High-Performance Computing (HPC) Projects

This repository documents my practical work for the **High-Performance Computing Course (Fall 2026)** at USI. It contains my project reports and modified source code.

The projects were run on the **Bre HPC cluster at [CSCS](https://www.cscs.ch/) (Swiss National Supercomputing Center)**.

The Bre Cluster is a Linux based HPC environment and it uses Slurm for job scheduling. With it I wrote batch scripts, allocated computational resources, managed jobs, configured software environments through the module system, and executed applications across multiple compute nodes.

Throughout the course, I gained practical experience in both shared-memory parallel programming with OpenMP and distributed-memory parallel programming with MPI.

## Attribution

The original skeleton source code was written by **Olaf Schenk** and **Aryan Eftekhari** and provided as part of the HPC course at USI.

My contributions have been to complete, modify, parallelize and optimize the code I was provided with. I then optimized the performance experiments on the HPC cluster and then analyzed the results and documented my work in the individual project reports. **The original code is not presented as my own work.**

## HPC Skills and Technologies

- **Programming:** C, C++, Python, MATLAB
- **Parallel programming:** OpenMP, MPI (Message Passing Interface)
- **HPC environment:** Bre cluster, Linux, Slurm, environment modules, batch scripts and resource allocation
- **Performance engineering:** Benchmarking, cache blocking, memory bandwidth, arithmetic intensity and Roofline analysis
- **Scalability:** Strong and weak scaling, speedup, parallel efficiency and performance bottleneck analysis
- **Graph Partitioning:** METIS in MATLAB, spectral and geometric partitioning, graph Laplacian, sparse matrices

## Projects

### Project 1 - Performance Analysis and Matrix Multiplication Optimization

Explored CPU performance, memory hierarchies, memory bandwidth and the Roofline model. Gained experience in hardware-aware optimization through cache blocking, data locality and benchmarking against Intel MKL.

### Project 2 - Shared-Memory Parallel Programming with OpenMP

Developed multithreaded applications in C/C++ using OpenMP. Focused on workload distribution, synchronization, reductions, false sharing and parallel efficiency.

### Project 3 - Parallel PDE Solver with OpenMP

Parallelized a nonlinear PDE solver using OpenMP, focusing on stencil operations, linear algebra kernels, strong and weak scaling, and identifying performance bottlenecks.

### Project 4 - Distributed-Memory Parallel Programming with MPI

Explored distributed-memory programming with MPI, focusing on inter-process communication, Cartesian topologies, domain decomposition, ghost cell exchanges and communication overhead.

### Project 5 - Distributed PDE Solver and HPC with Python

Extended the PDE solver to distributed-memory architectures using MPI, focusing on non-blocking communication, parallel I/O and multi-node scalability. Explored Python parallelization with mpi4py and dynamic load balancing.

### Project 6 - Large-Scale Graph Partitioning

Explored graph partitioning for domain decomposition and load balancing in HPC applications using MATLAB. Implemented spectral and inertial bisection algorithms and compared them with coordinate bisection and METIS. Focused on recursive bisection, multilevel k-way partitioning, edge-cut minimization, sparse adjacency matrices and spectral graph visualization.


### Project 7 - Coming soon

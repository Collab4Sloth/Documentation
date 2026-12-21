# Tutorials

This section provides practical tutorials and tips for using specific features of `SLOTH`.

## Available Tutorials

- **Tutorial 1 - SLOTH Input Files in a Nutshell**  
  Learn how a SLOTH input file is structured, from headers to time marching, and how each object fits in. Also available as [slides (PDF)](InputFile/SLOTH_input_files_in_a_nutshell.pdf).  
  → [Open the tutorial](InputFile/index.md)
- **Tutorial 2 - Coefficients with Sympy**  
  Learn how to describe the physics of a problem with `Coefficient` objects and how to generate your own coefficients from a JSON file with Sympy. Also available as [slides (PDF)](Coefficients/SLOTH_coefficients_with_Sympy.pdf).  
  → [Open the tutorial](Coefficients/index.md)
- **Tutorial 3 - Performing a Save/Restart Simulation**  
  Learn how to save the state of a simulation and restart it from a previously saved iteration.  
  → [Open the tutorial](SaveRestart/index.md)
- **Tutorial 4 - Using Adaptive Mesh Refinement**  
  Learn how to enable Adaptive Mesh Refinement.  
  → [Open the tutorial](AMR/index.md)
- **Tutorial 5 - Running in Parallel**  
  Learn how to run a simulation on several MPI processes: launching, distribution of the mesh, load balancing, solvers, outputs and restart.  
  → [Open the tutorial](Parallel/index.md)

## Benchmark Cases, Step by Step

Two tutorials build, line by line, the input file of a benchmark case of the [Examples](../../Examples/index.md): the [spinodal decomposition](Benchmarks/Spinodal/index.md) (PFHub benchmark 1) and the [sintering of two crystallites](Benchmarks/Sintering/index.md) (Biner, 2017). See [Benchmark cases, step by step](Benchmarks/index.md).

!!! info "More tutorials coming soon"
    This list is not exhaustive and will be expanded as new SLOTH features are documented.
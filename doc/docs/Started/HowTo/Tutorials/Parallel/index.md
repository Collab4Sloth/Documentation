# Running in parallel

`SLOTH` is parallel by design: every simulation runs with MPI, through the parallel objects of `MFEM` (`mfem::ParMesh`, `mfem::ParFiniteElementSpace`, `mfem::ParGridFunction`) and the parallel linear algebra of `HYPRE`. A simulation on one process is simply a parallel simulation with a single MPI rank. This page gathers what a user needs to know to run on several processes and links to the pages that describe each feature in detail.

## __Initialization__ {#initialization}

MPI and `HYPRE` are initialized once, at the beginning of `main`:

```c++
int main(int argc, char* argv[]) {
  Sloth::Init(argc, argv);
  // ...
}
```

`Sloth::Init` replaces the calls to `mfem::Mpi::Init` and `mfem::Hypre::Init`.

## __Launching a simulation__ {#launching}

A `SLOTH` executable is launched with the MPI launcher of the installation (`mpirun`, `mpiexec`, `srun`, `ccc_mprun`...), the number of processes being given by the launcher:

```bash
mpirun -np 2 ./FissionGas2Dtest0gp -mono -t 4000 -dtmax 20
```

On a computing cluster, simulations (and tests, see [Installation on a cluster](../../../Installation/cluster.md)) must be run on compute nodes, not on login nodes.

## __Distribution of the mesh__ {#mesh-distribution}

The mesh is distributed between the MPI processes when the `SpatialDiscretization` object is built (see [Meshing](../../../../Documentation/User/SpatialDiscretization/Meshing/index.md)):

- **Meshes read from one `GMSH` file or built with `MFEM` meshing functions**: the whole mesh is first built on each process, then partitioned by `MFEM` into an `mfem::ParMesh`. Each process then keeps only its own elements. No action is needed from the user.
- **Pre-partitioned `GMSH` meshes**: for large meshes, the mesh can be partitioned once and for all with the `MFEM` miniapp `mesh-explorer`, then read directly from the partitioned files. The number of processes must then be equal to the number of files. See [GMSH Split Meshes](../../../../Documentation/User/SpatialDiscretization/Meshing/index.md#gmsh-split-meshes).

Several `SpatialDiscretization` objects can share the same mesh, and therefore the same partition (see [shared meshes](../../../../Documentation/User/SpatialDiscretization/Meshing/index.md#shared-mesh)).

## __Load balancing with AMR__ {#load-balancing}

Adaptive mesh refinement concentrates the elements near the interfaces, and therefore on some processes. The mesh can be redistributed between processes after each AMR pass with `Parameter("rebalance", true)`, and the balance can be checked with the `Verbose` verbosity level.

Rebalancing moves elements and data between processes. To avoid rebalancing for a small imbalance, `Parameter("rebalance_tolerance", ...)` sets a threshold: the mesh is rebalanced only if the largest number of elements per process exceeds `rebalance_tolerance` times the mean. The default value, `1`, rebalances as soon as the load is not perfectly balanced; a value such as `1.1` tolerates a 10 % imbalance. `rebalance_tolerance` must be greater than or equal to 1 and can only be given with `rebalance` set to `true`.

```c++
auto amr_params = Parameters(Parameter("max_elem_error", 1.e-6), Parameter("amr_max_level", 3),
                             Parameter("rebalance", true), Parameter("rebalance_tolerance", 1.1));
```

See [Load balancing](../../../../Documentation/User/AMR/index.md#load-balancing).

## __Visualizing the partition__ {#partition}

An `MPI_Problem` stores, for each degree of freedom, the rank of the process that owns it. Saved like any other variable, it shows how the mesh is distributed between processes. See [MPI problems](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/Remainder/index.md#mpi) and the example of the [AMR page](../../../../Documentation/User/AMR/index.md#load-balance-check).

## __Solvers and preconditioners__ {#solvers}

The `HYPRE` linear solvers and preconditioners (default: `HYPRE_GMRES` with `HYPRE_ILU`) work on parallel matrices distributed between the processes. The parallel direct solver `MUMPS` is also available: with one MPI process per core, the number of OpenMP and BLAS threads must be set to one (see the [MUMPS warning](../../../../Documentation/User/Solvers/index.md#direct-solvers)). The choice of the preconditioner matters for parallel efficiency: `HYPRE_BOOMER_AMG` may be preferred to `HYPRE_ILU` on large meshes. See [Solvers](../../../../Documentation/User/Solvers/index.md).

## __Outputs and restart__ {#outputs}

- `ParaView` outputs gather the contributions of all processes (see [Post-Processing](../../../../Documentation/User/PostProcessing/index.md)).
- Grid functions saved for a restart are written by each process in its own file, `<variable_name>_<iteration>.gf.<MPI_rank>`. A simulation can only be restarted with the same mesh, the same finite element spaces and **the same number of MPI processes**. See [Save/Restart](../SaveRestart/index.md).

## __Profiling__ {#profiling}

The timetable of the [profiling tools](../../../../Documentation/User/Profiling/index.md) gives, for each timed section, the minimum, mean and maximum times over the processes and the imbalance between them. A large imbalance in the solve sections usually points to a poorly balanced mesh.

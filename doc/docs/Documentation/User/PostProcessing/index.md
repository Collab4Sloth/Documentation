# Post-Processing

This page presents all Post-processing features and describes all parameters with their default values.

Definition of a post-processing for `SLOTH` is made with a C++ object of type `PostProcessing`.

`PostProcessing` is a template class instantiated with three template parameters: first, the kind of finite element; second, the data format for saving results; and third, the spatial dimension.

The kind of finite element refers to a C++ class that inherits from the `mfem::FiniteElementCollection`. This class manages all collections of finite elements provided by `MFEM`.
Currently, the most commonly used finite element collection in `SLOTH` is `mfem::H1_FECollection`, which corresponds to arbitrary-order H1-conforming continuous finite elements.

The dimension is simply an integer that can be 1, 2, or 3.

The data format refers to a C++ class that inherits from the `mfem::DataCollection`. This class manages all collections of data provided by `MFEM`.
The development team primarily uses [`ParaView`](https://www.paraview.org) to visualize results, which corresponds to the `mfem::ParaviewDataCollection` C++ class.

!!! notes "Use of alternative software for visualizing results"
    Users are free to employ alternative visualization software such as `VisIt`.
    In that case, please contact the development team so that an interface to the `mfem::VisitDataCollection` class can be provided.

!!! example "Alias declaration for `PostProcessing` class template"
    The alias `PST` is provided by `SLOTH` namespaces (see the [Aliases page](../Aliases/index.md)) for `PostProcessing` class template.
        
Without loss of generality, the alias `PST` is used in this page in order to simplify each code snippet.

The `PST` object must be defined by:

- the spatial discretisation (see [Meshing](../SpatialDiscretization/Meshing/index.md));
- a set of parameters (see [Parameters](../Parameters/index.md)).

!!! example "Declaration of a `PostProcessing` object"
    ```c++
    auto post_processing = PST(&spatial, pst_parameters);
    ```
    This example shows how to declare a `PST` object with the spatial discretisation `spatial` and the parameters `pst_parameters`.


## Optional post-processing

`PST` objects are optional when defining a `Problem`.

A `Problem` can therefore be defined either with or without an associated `PST` object.

!!! example "Problem definition with post-processing"
    ```c++
    auto ch_pst = PST(&spatial, pst_parameters);
    PB ch_pb("CahnHilliard", ch_oper, ch_vars, {ch_coef, ch_coef}, ch_pst, ac_vars);
    ```

!!! example "Problem definition without post-processing"
    ```c++
    PB ch_pb("CahnHilliard", ch_oper, ch_vars, {ch_coef, ch_coef}, ac_vars);
    ```

When no `PST` object is provided, no ParaView output or specialized post-processing output is associated with the `Problem`.

## Shared post-processing for multiphysics simulations

A single `PST` object can be shared by several `Problem` objects. This makes it possible to save the variables of several coupled problems in a common ParaView file and to use a common post-processing directory.

!!! example "Two problems with separate post-processing objects"
    ```c++
    auto ch_pst = PST(&spatial, pst_parameters);
    PB ch_pb("CahnHilliard", ch_oper, ch_vars, {ch_coef, ch_coef}, ch_pst, ac_vars);

    auto ac_pst = PST(&spatial, pst_parameters);
    PB ac_pb("AllenCahn", ac_oper, ac_vars, {ac_coef, ac_coef}, ac_pst, ch_vars);
    ```

    In this case, the variables for the Cahn-Hilliard and Allen-Cahn problems are saved in two separate VTK files.

    If specialized post-processing is enabled, the global specialized file `time_specialized.csv` is generated separately in each problem's post-processing directory.

!!! example "Two problems sharing a common post-processing object"
    ```c++
    auto common_pst = PST(&spatial, pst_parameters);

    PB ch_pb("CahnHilliard", ch_oper, ch_vars, {ch_coef, ch_coef}, common_pst, ac_vars);
    PB ac_pb("AllenCahn", ac_oper, ac_vars, {ac_coef, ac_coef}, common_pst, ch_vars);
    ```

    In this case, the variables for both the Cahn-Hilliard and Allen-Cahn problems are saved in the same VTK file.

    If specialized post-processing is enabled, the specialized files for both problems are generated in the common post-processing directory.

    To avoid naming conflicts and duplicated files, generated specialized files are automatically prefixed with the name of the corresponding `Problem` and, when applicable, with the name of the coupling.

Each `PST` object is associated with one or more [`Problem`](../MultiPhysicsCouplingScheme/Problems/index.md) objects, and the [`Variables`](../Variables/index.md) associated with these problems are saved in the corresponding `ParaView` file.

## ParaView output parameters

The parameters allowed with `PostProcessing` for visualizing data with `ParaView` are summarized in Table 1.

| Parameter Name | Type | Default Value | Description |
|----------------|------|---------------|-------------|
| `"main_folder_path"` | `std::string` | | Root directory for saving all results |
| `"calculation_path"` | `std::string` | | Directory for saving the results of the problem |
| `"force_clean_output_dir"` | `bool` | `false` | Flag to force cleaning of the root directory |
| `"frequency"` | `int` | | Data output frequency |
| `"iterations_list"` | `std::vector<int>` | | Iteration indices for data output. Used only if `"frequency"` is not provided |
| `"times_list"` | `std::vector<double>` | | Times for data output. Used only if `"frequency"` is not provided. Can be combined with `"iterations_list"` |
| `"save_var_old"` | `bool` | `false` | Also save the previous time level of each variable, as `<name>_old` (see [below](#save-var-old)) |

: Table 1 - Parameters allowed with `PostProcessing` for visualizing data with `ParaView`

### Previous time level of the variables {#save-var-old}

With `Parameter("save_var_old", true)`, each `ParaView` output also contains, for each variable `<name>`, its value at the previous time step, as a field named `<name>_old`. Both fields are written in the same output and on the same mesh (after an AMR pass, the previous time level has already been transferred to the new mesh): time derivatives, e.g. `(phi - phi_old)/dt`, can be computed directly in `ParaView`. This works with `"frequency"`, `"iterations_list"`, `"times_list"` and adaptive time stepping.

## Specialized post-processing

In addition to visualizing [`Variables`](../Variables/index.md) with `ParaView`, some results can also be exported in `CSV` format.

The `time_specialized.csv` file contains:

- The $`L^2`$ and $`L^\infty`$ norms of the error for each variable with an analytical solution;
- The energy of the problem (column `Density[J.m-3]`, see [Energies of the system](#energies));
- The interface energy of the problem (column `Sigma[J.m-3]`, for phase-field problems, see [Energies of the system](#energies));
- The spatial average of the variable over the computational domain, if requested with the `"integral_to_compute"` parameter;
- The integral over the domain of the coefficients registered with `set_integral_coefficients` (columns `<name>_integral[-]`, see [Problems](../MultiPhysicsCouplingScheme/Problems/PDEs/index.md#set-integral-coefficients)).
- The number of degrees of freedom of the problem, summed over all its variables and all the MPI processes (column `DOFs[-]`), if requested with the `"enable_compute_dofs"` parameter. With Adaptive Mesh Refinement, it gives the evolution of the size of the problem.

The parameters allowed with `PostProcessing` for exporting specialized values in the `time_specialized.csv` file are summarized in Table 2.

| Parameter Name | Type | Default Value | Description |
|----------------|------|---------------|-------------|
| `"enable_save_specialized_at_iter"` | `bool` | `true` | By default, specialized values are written to the `CSV` files as soon as they are computed. If `false`, they are kept in memory and written at the end of the simulation |
| `"specialized_frequency"` | `int` | `1` | Frequency, in iterations, at which specialized values are computed: they are computed at iterations that are multiples of `"specialized_frequency"` (`1`: every iteration) |
| `"iso_val_to_compute"` | `MapStringDouble` | | Map of isovalues for each variable. The key must match the name of a `Variable` |
| `"integral_to_compute"` | `MapString2Double` | | Map of lower and upper bounds used to compute the average value of each variable. The key must match the name of a `Variable` |
| `"enable_compute_energies"` | `bool` | `true` | Indicates whether energies are calculated |
| `"enable_compute_dofs"` | `bool` | `false` | Indicates whether the number of degrees of freedom of the problem is written (column `DOFs[-]`) |
| `"iterations_list_save_gf"` | `std::vector<int>` | | Iterations at which variables are saved as MFEM `GridFunction` files |
| `"csv_precision"` | `int` | `6` | Number of significant digits of the values written in the `CSV` files. Use `17` to write the values exactly, for instance to check a conservation law to the machine precision |

: Table 2 - Parameters allowed with `PostProcessing` to save specialized values in the `time_specialized.csv` file

The `iterations_list_save_gf` parameter specifies the iterations at which variables are saved as MFEM `GridFunction` files.
By default, the files are written to a directory named `GF`. This location can be customized using the `gf_folder_path` parameter (type `std::string`). Each file follows the naming convention `<variable_name>_<iteration>.gf.<MPI_rank>`. For example, `eta_2.gf.000010` corresponds to the variable `eta` saved at iteration `2` on MPI rank `10`.

### Frequency of specialized values {#specialized-frequency}

Specialized values (errors, isovalues, integrals and energies) are computed every `"specialized_frequency"` iterations, independently of the `"frequency"` used for `ParaView` outputs. By default (`1`), they are computed at every iteration.

Computing energies can be expensive, in particular for problems with many variables or for partitioned schemes where each `Problem` computes its own energy. In that case, a larger `"specialized_frequency"` can significantly reduce the cost of the post-processing.

`"specialized_frequency"` controls **when** specialized values are computed, while `"enable_save_specialized_at_iter"` controls **when** they are written:

| `"enable_save_specialized_at_iter"` | `"specialized_frequency"` | Behaviour |
|----------------|------|-------------|
| `true` (default) | `1` (default) | Computed and written at every iteration |
| `true` | `N` | Computed and written every `N` iterations |
| `false` | `1` | Computed at every iteration, written at the end of the simulation |
| `false` | `N` | Computed every `N` iterations, written at the end of the simulation |

: Table 3 - Combination of `"enable_save_specialized_at_iter"` and `"specialized_frequency"`

!!! warning "Reading `CSV` files written with `specialized_frequency` greater than 1"
    Each line of a `CSV` file contains its own iteration (`Iter[-]`), time step (`Dt[s]`) and time (`Time[s]`). When `"specialized_frequency"` is greater than 1, consecutive lines no longer correspond to consecutive iterations: post-processing scripts must rely on these columns, not on line numbers.

    The last iteration of the simulation is written only if it is a multiple of `"specialized_frequency"`.

!!! notes "Specialized values of `Calphad` problems"
    `"specialized_frequency"` applies to the specialized values computed by PDE problems. Specialized values of `Calphad` problems (`calphad.csv`) are produced during their own resolution and follow only `"enable_save_specialized_at_iter"`.

Isovalues are not stored in the `time_specialized.csv` file. Instead, the parameter `"iso_val_to_compute"` generates separate `CSV` files, one for each variable.

!!! warning "On the dimension of `iso_val_to_compute` and `integral_to_compute`"
    The parameters `"iso_val_to_compute"` and `"integral_to_compute"` must have exactly the same number of entries as the number of variables.

!!! warning "On the lower and upper bounds used with `integral_to_compute`"
    Lower and upper bounds are used to limit the calculation of the integral to specific values of the variables. For example, it can be useful to compute the volume of a bubble corresponding to a phase indicator lower than $0.5$.

### Energies of the system {#energies}

By default (`"enable_compute_energies"` set to `true`), the energies of the system are computed with the current values of the variables, from the coefficients of the first variable of the problem:

- a coefficient of type `Glossary::FreeEnergy` is **required**: an exception is raised if it is missing,
- a coefficient of type `Glossary::GradEnergy` is optional.

| Coefficients of the first variable | `Density[J.m-3]` | `Sigma[J.m-3]` |
|------------------------------------|------------------|----------------|
| `FreeEnergy` $`f(u)`$ | $`\int_\Omega f`$ | not written |
| `FreeEnergy` $`f(u)`$ and `GradEnergy` $`g(\nabla u)`$ | $`\int_\Omega (f + g)`$ | $`2\int_\Omega g`$ |
| [variational](../Coefficients/index.md#variational) `FreeEnergy` $`f(u, \nabla u)`$ | $`\int_\Omega f`$ | $`2\int_\Omega \left(f(u, \nabla u) - f(u, 0)\right)`$ |

: Table 4 - Energies of the system written in the `time_specialized.csv` file

`Sigma[J.m-3]` is written only if the energies have an interface part, that is if a `GradEnergy` coefficient is given or if the `FreeEnergy` coefficient is variational. With a variational free energy, the interface part is the contribution of the gradient terms, so that `GradEnergy` must not be given.

The energies are integrated element by element with a quadrature rule of order $`2p+3`$ ($`p`$: order of the finite elements). The variables of the free energy are the first variables of the problem: for instance, for the [Cahn-Hilliard equations](../MultiPhysicsCouplingScheme/Problems/PDEs/index.md#integrators), the phase-field variables, and not the chemical potentials.

See the dedicated page of the user manual for more details about the definition of `SLOTH` [coefficients](../Coefficients/index.md).

!!! example "Example of `PostProcessing` with parameters"
    The following example assumes the existence of a `Variable` named `"phi"` for Cahn-Hilliard equations.

    The results are saved in the `Saves/CahnHilliard` directory at each time step (see `"frequency"`).

    Specialized values are also written at each time step, including the average value of `"phi"`.

    ```c++
    const std::string& main_folder_path = "Saves";
    const std::string& calculation_path = "CahnHilliard";
    const int frequency = 1;
    std::map<std::string, std::tuple<double, double>> map_threshold_integral = {
        {"phi", {-1.1, 1.1}}
    };
    bool save_specialized_at_iter = true;

    auto pst_parameters = Parameters(
        Parameter("main_folder_path", main_folder_path),
        Parameter("calculation_path", calculation_path),
        Parameter("frequency", frequency),
        Parameter("integral_to_compute", map_threshold_integral),
        Parameter("enable_save_specialized_at_iter", save_specialized_at_iter));

    auto post_processing = PST(&spatial, pst_parameters);
    ```

!!! example "Computing specialized values every 10 iterations"
    For long simulations, specialized values can be computed less often than every iteration, here every 10 iterations, while `ParaView` outputs are saved every 100 iterations:

    ```c++
    auto pst_parameters = Parameters(
        Parameter("main_folder_path", main_folder_path),
        Parameter("calculation_path", calculation_path),
        Parameter("frequency", 100),
        Parameter("specialized_frequency", 10),
        Parameter("integral_to_compute", map_threshold_integral));
    ```
## Post-processing Coefficients in VTK output {#coefficients}

In addition to `Variables`, a `PST` object can also export named [`Coefficient`](../Coefficients/index.md) objects — quantities computed from the solved variables, not resolved by the system, but useful for visualization or diagnostics (e.g. an interpolation function, an order-parameter norm used to check the multiphase-field normalization constraint, ...).

A coefficient must be given a name and registered on a [`Problem`](../MultiPhysicsCouplingScheme/Problems/index.md) with `set_vtk_coefficients`:

!!! example "Registering a Coefficient for VTK output"
    ```c++
    Coefficient squares(Glossary::PhaseField, Scheme::Implicit, Squares());
    squares.set_name("Squares");

    phase_field_pb.set_vtk_coefficients({squares});
    ```

At each post-processing step, every registered coefficient is projected onto a grid function and saved to the VTK output under its name, alongside the usual `Variables`.

!!! note "Storage and unified/non-unified output"
    This feature is compatible with both unified and non-unified VTK post-processing (see [Shared post-processing for multiphysics simulations](#shared-post-processing-for-multiphysics-simulations)).
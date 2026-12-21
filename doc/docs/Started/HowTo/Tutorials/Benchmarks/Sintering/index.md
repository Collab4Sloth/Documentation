# Sintering of Two Crystallites, a Coupled Problem

This tutorial builds the input file of a coupled multiphase case: the sintering of two particles of Biner (2017), with a Cahn-Hilliard problem for the density and an Allen-Cahn problem for the grains. It follows the tutorials [SLOTH Input Files in a Nutshell](../../InputFile/index.md) and [Spinodal Decomposition, Step by Step](../Spinodal/index.md).

The case, its parameters and its results are described in [Example 1 of the multiphase-field examples](../../../../Examples/Multiphasefield/example1/index.md). The complete input file is [tests/Studies/sintering/test1/main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/sintering/test1/main.cpp); the code shown here is a simplified version of it (the repository file adds command-line options and AMR).

!!! tip "Slides"
    This tutorial is also available as a slide deck: [download the PDF](SLOTH_sintering_two_crystallites.pdf).

Compared with the spinodal decomposition, three things are new:

- **two problems** instead of one, weakly coupled;
- **auxiliary variables**: the fields one problem reads from the other;
- **one unified post-processing** shared by both problems.

## 1. The Case

Two discs of the same material touch at one point, a large one (radius 10, centre (25, 20)) and a small one (radius 5, centre (25, 35)), in an isolated square $`[0,50]^2`$. Three fields describe the state: the density $`c`$ (1 in matter, 0 in the vapour, conserved) and one order parameter per grain, $`\eta_1`$ and $`\eta_2`$ (not conserved). The example page writes $`\rho`$ for the density; the code and this tutorial use $`c`$.

The free energy density has a double well in $`c`$ weighted by $`A`$ and a polynomial in the grain fields weighted by $`B`$:

```math
f = A c^2(1-c)^2 + B\left[c^2 + 6(1-c)\sum_i \eta_i^2 - 4(2-c)\sum_i \eta_i^3 + 3\Big(\sum_i \eta_i^2\Big)^2\right]
```

The mobility of Cahn-Hilliard opens four diffusion paths (volume, vapour, surface, grain boundary):

```math
D = D_{vol}\,p(c) + D_{vap}\,(1-p(c)) + D_{surf}\,c(1-c) + D_{gb}\sum_i\sum_{j\neq i}\eta_i\eta_j,
\qquad p(c) = c^3(10 - 15c + 6c^2)
```

Surface diffusion dominates ($`D_{surf} = 16`$ against $`D_{vol} = 0.04`$): matter moves along the free surface and builds a neck at the contact, which replaces free surface by grain boundary and lowers the energy.

- **Cahn-Hilliard** (split form, unknowns $`c`$, $`\mu`$) moves matter: the integral of $`c`$ is conserved.
- **Allen-Cahn** (unknowns $`\eta_1`$, $`\eta_2`$) relaxes each grain field.
- The two are coupled only through $`f`$ and $`D`$: Cahn-Hilliard needs $`\eta_1, \eta_2`$, Allen-Cahn needs $`c`$.

## 2. The Input File in Four Parts

| Part | Content |
|---|---|
| 1. Headers and parallelism | `Sloth2D`, `SinteringCoefficients.hpp`, MPI, Hypre, profiling |
| 2. Spatial discretization | $`\Omega = [0,50]^2`$, 200 × 200 Q1 elements, homogeneous Neumann on the 4 edges |
| 3. Multiphysics coupling | Cahn-Hilliard ($`c`$, $`\mu`$) and Allen-Cahn ($`\eta_1`$, $`\eta_2`$) in one `Coupling`, one unified post-processing |
| 4. Time marching | implicit Euler, $`\Delta t = 10^{-4}`$ up to $`t = 2`$ |

### Part 1 – Headers and parallelism

Identical to the spinodal case, with `SinteringCoefficients.hpp` and `Sloth::Init(argc, argv)`.

### Part 2 – Spatial discretization

```cpp
SPA spatial("InlineSquareWithQuadrangles", 1, 0, std::make_tuple(200, 200, 50., 50.));
auto boundaries = {Boundary("lower", 0, "Neumann"), Boundary("right", 1, "Neumann"),
                   Boundary("upper", 2, "Neumann"), Boundary("left", 3, "Neumann")};
auto ch_bcs = BCS(&spatial, boundaries);  // Cahn-Hilliard
auto ac_bcs = BCS(&spatial, boundaries);  // Allen-Cahn
```

$`h = 0.25`$: an interface spans about 7 elements. Each problem owns its boundary conditions. With AMR, each variable gets its own `SPA` built on a shared non-conforming mesh (see the [AMR tutorial](../../AMR/index.md)).

### Part 3 – Multiphysics coupling

At each time step, one `Coupling` solves `ac_pb` then `ch_pb`. Each problem reads the unknowns of the other as auxiliary variables.

**Coefficients: the JSON file.** Six classes in one header:

| Class | variables | auxiliary_variables | Used as |
|---|---|---|---|
| `D` | `c` | `eta(1..2)` | Mobility of Cahn-Hilliard |
| `Gc` | `c` | `eta(1..2)` | FreeEnergy of Cahn-Hilliard |
| `Geta` | `eta(1..2)` | `c` | FreeEnergy of Allen-Cahn |
| `GradC` | `x` = $`\nabla c`$ | `eta(1..2)` | GradEnergy of Cahn-Hilliard |
| `Gradeta` | `eta(1..2)` | `x` = $`\nabla c`$ | GradEnergy of Allen-Cahn |
| `Gimp` | `c, eta(1..2)` | none | not used: for a monolithic solve |

`Gc` and `Geta` share the same expression, the free energy $`f`$; only the roles change. `variables` are differentiated by Sympy, `auxiliary_variables` are only read:

```json
{ "expression": "A * c * c * (1-c) * (1-c) + B * (c*c + 6*(1-c)*Sum(eta[i]*eta[i],(i,1,2)) - 4*(2-c)*Sum(eta[i]*eta[i]*eta[i],(i,1,2)) + 3 *(Sum(eta[i]*eta[i],(i,1,2)))^2 )",
  "constants": "(A:16.0),(B:1.0)",
  "variables": "eta(1..2)",
  "auxiliary_variables": "c",
  "class_name": "Geta",
  "outputfile": "SinteringCoefficients" }
```

`eta(1..2)` declares $`\eta_1`$, $`\eta_2`$ in the order of `VARS(ac_v1, ac_v2)`; `Sum(…, (i,1,2))` is a finite sum, expanded by the generator before differentiation. With N grains, only the bound changes. The grain-boundary term of `D` is written with single sums: `Sum(eta[i],(i,1,2))*Sum(eta[i],(i,1,2)) - Sum(eta[i]*eta[i],(i,1,2))`. See the tutorial [Coefficients with Sympy](../../Coefficients/index.md) for all JSON keys.

**Coefficients in `main.cpp`.**

```cpp
// Cahn-Hilliard
Coefficient ch_grad_energy(Glossary::GradEnergy, Scheme::Implicit, GradC());
Coefficient ch_energy(Glossary::FreeEnergy, Scheme::Implicit, Gc());
Coefficient ch_capillary(Glossary::Capillary, 5.);
Coefficient ch_mobility(Glossary::Mobility, Scheme::Explicit, D());
Coefficients ch_coeffs(ch_energy, ch_capillary, ch_mobility, ch_grad_energy);
// Allen-Cahn
Coefficient ac_grad_energy(Glossary::GradEnergy, Scheme::Implicit, Gradeta());
Coefficient ac_energy(Glossary::FreeEnergy, Scheme::Implicit, Geta());
Coefficient ac_capillary(Glossary::Capillary, 2.0);
Coefficient ac_mobility(Glossary::Mobility, 10.0);
Coefficients ac_coeffs(ac_energy, ac_capillary, ac_mobility, ac_grad_energy);
```

The energies are implicit (exact derivatives in the Newton Jacobian); `D` is explicit, evaluated with the fields of the previous step.

**Variables and auxiliary variables.**

```cpp
auto ch_v1 = VAR(&spatial, ch_bcs, "c", Glossary::PhaseField, 2, ch_initial_condition);
auto ch_v2 = VAR(&spatial, ch_bcs, "mu", Glossary::ChemicalPotential, 2, ch_initial_condition_mu);
auto ch_vars = VARS(ch_v1, ch_v2);
auto ac_v1 = VAR(&spatial, ac_bcs, "eta_1", Glossary::PhaseField, 2,
                 AnalyticalFunctions<DIM>(ac_initial_condition_1));
auto ac_v2 = VAR(&spatial, ac_bcs, "eta_2", Glossary::PhaseField, 2,
                 AnalyticalFunctions<DIM>(ac_initial_condition_2));
auto ac_vars = VARS(ac_v1, ac_v2);
```

The initial conditions are indicator functions of the discs. The same `VARS` objects play two roles:

| Problem | primary | auxiliary |
|---|---|---|
| `ch_pb` | `ch_vars` ($`c`$, $`\mu`$) | `ac_vars` ($`\eta_1`$, $`\eta_2`$) |
| `ac_pb` | `ac_vars` ($`\eta_1`$, $`\eta_2`$) | `ch_vars` ($`c`$, $`\mu`$) |

**Operators.**

```cpp
std::vector<SPA*> spatials{&spatial, &spatial};
TransientOPE ch_oper(spatials, {"CahnHilliard"}, TimeScheme::EulerImplicit, "SplitTimeDerivative");
TransientOPE ac_oper(spatials, {"AllenCahn"}, TimeScheme::EulerImplicit, "TimeDerivative");
auto newton = Parameters(Parameter("description", "Newton solver "), Parameter("print_level", 1),
                         Parameter("rel_tol", 1.e-10), Parameter("abs_tol", 1.e-14));
ch_oper.overload_nl_solver(NLSolverType::NEWTON, newton);
ac_oper.overload_nl_solver(NLSolverType::NEWTON, newton);
```

**One post-processing for both problems.**

```cpp
std::map<std::string, std::tuple<double, double>> map_threshold_integral = {{"c", {-1.1, 1.1}}};
auto param_unified_pst = Parameters(
    Parameter("main_folder_path", "Saves"),
    Parameter("calculation_path", "CahnHilliard_AllenCahn"),
    Parameter("iterations_list", std::vector<int>{0, 100, 5000, 12500, 20000}),
    Parameter("enable_save_specialized_at_iter", true),
    Parameter("specialized_frequency", 1),
    Parameter("integral_to_compute", map_threshold_integral));
auto unified_pst = PST(&spatial, param_unified_pst);
```

All fields ($`c`$, $`\mu`$, $`\eta_1`$, $`\eta_2`$) are written in one folder, at the steps of `iterations_list`.

**Problems and coupling.**

```cpp
TransientPB ch_pb("Cahn-Hilliard", ch_oper, ch_vars, {ch_coeffs, ch_coeffs}, unified_pst, ac_vars);
TransientPB ac_pb("Allen-Cahn", ac_oper, ac_vars, {ac_coeffs, ac_coeffs}, unified_pst, ch_vars);
auto cc = Coupling("Main coupling", ac_pb, ch_pb);  // order of resolution
```

The last argument of `TransientPB` is the auxiliary variables. The coupling solves Allen-Cahn first, then Cahn-Hilliard with the new grain fields, once per step, without fixed-point iteration: a weak (staggered) coupling. A strong coupling would be one monolithic problem with the four unknowns (class `Gimp`).

### Part 4 – Time marching

```cpp
auto time_params = Parameters(
    Parameter("initial_time", 0.0),
    Parameter("final_time", 2.0),
    Parameter("time_step", 1.e-4),
    Parameter("vtk_unified", true));
auto time = TimeDiscretization(time_params, cc);
time.solve();
```

20 000 steps, as in Figure 4.12 of Biner. In the repository, the regression test `Sintering2Dtest1` runs two steps only; the full run is registered with the CMake option `SINTERING_LONG_TESTS=ON` and launched with `ctest -L LONG` (see [Long simulations](../../../../Quality/quality.md#long_tests)).

## 3. Results

A neck forms at the contact, then widens; the silhouette becomes a pear and the grain boundary flattens. Compare with Figure 4.12 of Biner (2017).

![Sintering of two particles](../../../../Examples/Multiphasefield/example1/img/anim_sintering.gif){width=400px}

The results at steps 100, 5 000, 12 500 and 20 000 and the comparison between the uniform and AMR runs are given in [Example 1](../../../../Examples/Multiphasefield/example1/index.md).

## 4. Going Further

1. **A slower grain boundary**: set `(dgb:0.16)` in `D`, regenerate the header, rerun; `main.cpp` is unchanged.
2. **Three grains**: `eta(1..3)` and `(i,1,3)` in the JSON; a third disc in $`c`$, a variable `eta_3` and its initial condition in `main.cpp`. See [Example 2](../../../../Examples/Multiphasefield/example2/index.md) for nine grains.
3. **Adaptive mesh refinement**: a 50 × 50 coarse mesh refined twice in the interfaces gives the same finest mesh as the uniform case (solution: the same `main.cpp` with `--amr -n 50 -al 2`, test `test1_amr`; see the [AMR tutorial](../../AMR/index.md)).

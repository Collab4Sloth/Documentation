
# **Example 7: conservation in a periodic 3D box**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/periodic3d/main.cpp)
- JSON file to define the nonlinear mobility: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/periodic3d/coefficients.json)
- Python file for the conservation: [check_inventory.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/check_inventory.py)


### __Statement of the problem__ 

This test checks the conservation of a diffusion equation on a periodic 3D mesh, and the independence of the results on the number of MPI processes. It uses the box and the mesh of the [example 5](../example5/index.md), and the integrators of the chemical potentials of the monolithic scheme (`AllenCahn` integrator with `FreeEnergy` $`0`$, `Capillary` $`1`$ and `Mobility` $`D`$, `TimeDerivative` integrator):

```math

\begin{align}
\frac{\partial c}{\partial t}&= \nabla\cdot\left(D\nabla c\right) \text{ in }\Omega
\end{align}

```

The domain $`\Omega`$ is the box $`[0,L_x]\times[0,L_y]\times[0,L_z]`$ with $`L_x = 1039.23`$, $`L_y = 1200`$ and $`L_z = 280`$. With the option `-nl`, the mobility is nonlinear and implicit, $`D(1 + c^2)`$, defined in the JSON file.

### __Initial condition__

```math

\begin{align}
c = 1 + \frac{1}{2}\sin\frac{2\pi x}{L_x}\cos\frac{2\pi y}{L_y}\sin\frac{2\pi z}{L_z}
\end{align}

```

The initial condition is periodic, and its integral is $`L_xL_yL_z`$.

<figure markdown="span">
    ![periodic3d_ic](img/periodic3d_ic.png){  width=500px}
    <figcaption>Figure 1: initial condition, slice at a quarter of the height of the box
    </figcaption>
</figure>

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `control_diffusivity` | diffusion coefficient (option `-D`) | $`D`$ | $`100`$ |

### __Boundary conditions__

Periodic boundary conditions are prescribed in the three directions.

### __Numerical scheme__

- Time integration: implicit Euler over the interval $`t\in[0,20]`$ with a time-step $`\delta t=5`$
- Spatial discretization: periodic box of hexahedra of size $`30`$ nm (option `-dx`, $`35\times40\times9`$ hexahedra)
- Newton solver, HYPRE_GMRES preconditioned by HYPRE_BOOMER_AMG

The integral of $`c`$ is written with 17 significant digits (`"csv_precision"`) in the column `c_integral` of the file `time_specialized.csv`. With the option `-nl`, it is also computed by [`set_integral_coefficients`](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#set-integral-coefficients) (column `c_coef_integral`).

!!! note "Non-regression tests"
    The test is registered with the CMake option `FISSIONGAS_3D_TESTS`: on 2 MPI processes and with hexahedra of size $`60`$ nm, the relative drift of the integral of $`c`$ must be below $`10^{-12}`$ (script `check_inventory.py`).

### __Results__ 

The integral of $`c`$ is constant up to the round-off errors, with the linear and the nonlinear mobility, and the results do not depend on the number of MPI processes (1, 4 and 12 processes).

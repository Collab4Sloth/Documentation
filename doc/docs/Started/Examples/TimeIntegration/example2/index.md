
# **Example 2: convergence in time of the θ-scheme (Crank-Nicolson)**

### __Files__ 

- Cahn-Hilliard equations: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test5_bdf2/main.cpp), reference results: [convergence_output_ref.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test5_bdf2/ref/convergence_output_ref.csv)
- Allen-Cahn equation: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/AllenCahn/2D_periodic/test3_bdf2/main.cpp), reference results: [convergence_output_ref.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/AllenCahn/2D_periodic/test3_bdf2/ref/convergence_output_ref.csv)
- Fick's law: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Diffusion/2D/test6/main.cpp), reference results: [convergence_output_ref.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Diffusion/2D/test6/ref/convergence_output_ref.csv)
- Fourier's law: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/HeatTransfer/2D/test10/main.cpp), reference results: [convergence_output_ref.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/HeatTransfer/2D/test10/ref/convergence_output_ref.csv)
- Advection: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Advection/2D/test1/main.cpp), reference results: [convergence_output_ref.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Advection/2D/test1/ref/convergence_output_ref.csv)
- Post-processing script: [time_convergence.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/tools/time_convergence.py)


### __Statement of the problem__ 

These tests verify the order of convergence in time of the [θ-scheme](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#theta) with $`\theta = 1/2`$ (Crank-Nicolson), defined per integrator with the parameters `"<integrator>.theta"`, for all the integrators implementing it. The time step is divided by two from one run to the next, on a fixed mesh fine enough so that the spatial error stays below the smallest time error. The $`L^2`$ error at the final time is expected to decrease as $`\delta t`$ with the implicit Euler scheme and as $`\delta t^2`$ with the Crank-Nicolson and BDF2 schemes.

=== "Cahn-Hilliard and Allen-Cahn"

    Same manufactured solutions as in the [example 1](../example1/index.md). With the Crank-Nicolson scheme:

    - the gradient term is treated by the θ-scheme (`"CahnHilliard.theta"` or `"AllenCahn.theta"` set to $`0.5`$),
    - the derivative of the double-well potential is the [average vector field](../../../../Documentation/User/Coefficients/index.md#average) over the time step, with a Gauss rule exact for the quartic potential,
    - the source term of the manufactured solution is evaluated at $`t^{n+1/2}`$ (`"SourceTerm.theta"` set to $`0.5`$).

    ```c++
    Coefficient free_energy(Glossary::FreeEnergy, Scheme::SemiImplicit,
                            AverageCoefficient(&fw, QuadRule::gauss(3), Average::Gradient));
    auto theta_params = Parameters(Parameter("CahnHilliard.theta", 0.5),
                                   Parameter("SourceTerm.theta", 0.5),
                                   Parameter("theta_implicit_first_step", false));
    ```

=== "Fick and Fourier"

    Diffusion equation on $`\Omega=[0,1]^2`$, $`t\in[0,1]`$, with unit coefficients ($`D=1`$ for Fick's law, $`\rho = c_p = k = 1`$ for Fourier's law):

    ```math
    \begin{align}
    \frac{\partial c}{\partial t}&= \nabla\cdot\left(D\nabla c\right) + S \text{ in }\Omega
    \end{align}
    ```

    with the manufactured solution $`c(x, y, t) = e^t \sin(\pi x)`$ (Dirichlet conditions on $`x=0`$ and $`x=1`$, Neumann conditions on $`y=0`$ and $`y=1`$). The mesh is made of $`160\times 2`$ $`\mathcal{Q}_2`$ elements. The θ-scheme is applied to the diffusion and source terms (`"Fick.theta"` or `"Fourier.theta"`, and `"SourceTerm.theta"`).

    The Fick test also runs the case `CrankNicolsonStart`, with the default first time step in implicit Euler (`"theta_implicit_first_step"` set to `true`), to check that this start-up procedure keeps the second order.

=== "Advection"

    Transport of a tanh interface without diffusion on $`\Omega=[0,1]^2`$, $`t\in[0,0.5]`$:

    ```math
    \begin{align}
    \frac{\partial \phi}{\partial t} + \nabla\cdot\left(\phi\,\mathbf{v}\right) = 0, \qquad \mathbf{v} = \mathbf{e}_x,
    \qquad
    \phi(x, y, t) = \frac{1}{2}\left(1 - \tanh\left(\frac{x - 0.25 - t}{0.1}\right)\right)
    \end{align}
    ```

    The solution is compared with the exact transported profile. The exact value is imposed on the inflow boundary and the outflow is free (`AdvectionBoundary` integrator, which uses the θ of the `Advection` integrator). The mesh is made of $`128\times 2`$ $`\mathcal{Q}_3`$ elements. Only the implicit Euler and Crank-Nicolson schemes are compared: the implicit Euler scheme adds a numerical diffusion of order $`\delta t`$ which smears the interface, while the Crank-Nicolson scheme is not dissipative.


### __Numerical scheme__

- Time integration: implicit Euler, BDF2 and Crank-Nicolson (`TimeScheme::EulerImplicit` with $`\theta = 1/2`$) with $`\delta t\in\{0.1, 0.05, 0.025, 0.0125\}`$, and implicit Euler and Crank-Nicolson with $`\delta t\in\{0.01, 0.005, 0.0025, 0.00125\}`$ for the advection test
- Spatial discretization: fixed meshes given above

!!! note "First time step"
    The first time step in implicit Euler, which is the default behaviour of the θ-scheme (see [First time step](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#theta-first-step)), is disabled in all the tests (`"theta_implicit_first_step"` set to `false`) except the `CrankNicolsonStart` case of the Fick test: its additional error, of order $`\delta t^2`$ with a larger constant, would delay the asymptotic regime with the coarsest time steps.

The script `time_convergence.py` reads the $`L^2`$ error at the final time of each run, writes the table of errors and fits the slope of each scheme. In the non-regression tests, a slope lower than the expected order stops the test, and the errors are compared with the reference results.


### __Results__ 

Figure 1 shows the $`L^2`$ error at the final time as a function of the time step. The fitted slopes are close to 2 for the Crank-Nicolson scheme with all the integrators.

| Test | Implicit Euler | BDF2 | Crank-Nicolson |
|------|----------------|------|----------------|
| Cahn-Hilliard | $`0.99`$ | $`1.96`$ | $`1.99`$ |
| Allen-Cahn | $`1.00`$ | $`2.06`$ | $`2.03`$ |
| Fick | $`0.99`$ | $`1.97`$ | $`2.00`$ ($`2.00`$ with the first step in implicit Euler) |
| Fourier | $`0.99`$ | $`1.97`$ | $`2.00`$ |
| Advection | $`0.89`$ | - | $`2.00`$ |

: Table 1 - Fitted slopes of the $`L^2`$ error at the final time

<figure markdown="span">
    ![theta_convergence](img/theta_time_convergence.png){  width=1000px}
    <figcaption>Figure 1: convergence in time of the implicit Euler, BDF2 and Crank-Nicolson schemes (reference results of the tests)
    </figcaption>
</figure>


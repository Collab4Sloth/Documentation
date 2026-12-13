
# **Example 2: diffusion-controlled growth of a plate**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0plate/main.cpp)
- JSON file to define the coefficients: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0plate/coefficients.json)
- Reference results for comparison: [time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0plate/ref/time_specialized.csv), [bdf2_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0plate/ref/bdf2_time_specialized.csv)
- Python file for the growth constant: [plate_growth.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0plate/plate_growth.py)
- Python file for the conservation of the solute: [check_inventory.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/check_inventory.py)


### __Statement of the problem__ 

This test reproduces the kinetics verification of the section III.C of Aagesen et al.[@aagesen2018grand]: a plate of the phase $`\beta`$ (concentration $`c_\beta = 0.9`$) grows into a supersaturated matrix of the phase $`\alpha`$ (concentration $`c_m = 0.15`$, equilibrium concentration $`c_\alpha = 0.1`$). The growth is controlled by the diffusion of the solute in the matrix.

Only half of the plate is computed, on the 1D domain $`\Omega = [0, 5000]`$. The order parameters $`\eta_\alpha`$ (matrix) and $`\eta_\beta`$ (plate) are coupled with the chemical potential $`\mu`$ of the solute:

```math

\begin{align}
\frac{\partial \eta_i}{\partial t}&= -L\left(\frac{\partial \omega}{\partial \eta_i} - \kappa\Delta\eta_i\right) \text{ in }\Omega, \qquad i\in\{\alpha, \beta\}
\\[6pt]
\frac{\partial \rho}{\partial t}&= \nabla\cdot\left(D\chi\nabla\mu\right) \text{ in }\Omega
\end{align}

```

where $`\omega`$ is the grand-potential density, $`\rho = -\partial\omega/\partial\mu`$ the density of the solute and $`\chi = \partial\rho/\partial\mu`$ its susceptibility:

```math

\begin{align}
\omega &= m\left[\sum_{i}\left(\frac{\eta_i^4}{4} - \frac{\eta_i^2}{2}\right) + \gamma\,\eta_\alpha^2\eta_\beta^2 + \frac{1}{4}\right] + h_\alpha\,\omega_\alpha(\mu) + h_\beta\,\omega_\beta(\mu)
\\[6pt]
\omega_p(\mu) &= -\frac{\mu^2}{2V_a^2k_p} - \frac{\mu\,c_p}{V_a},
\qquad
h_\alpha = \frac{\eta_\alpha^2}{\eta_\alpha^2 + \eta_\beta^2 + \varepsilon},
\qquad
h_\beta = \frac{\eta_\beta^2}{\eta_\alpha^2 + \eta_\beta^2 + \varepsilon}
\end{align}

```

$`\varepsilon = 10^{-12}`$ avoids the division by zero. $`\omega`$, $`\chi`$ and $`\rho`$ are defined in the JSON file.

The half-thickness of the plate is $`T = \int_\Omega \eta_\beta\,dx`$. Once the diffuse interface has relaxed, it grows as:

```math

\begin{align}
T(t) = x_0 + \alpha_1\sqrt{D\,t}
\end{align}

```

where the growth constant $`\alpha_1 = 2\lambda`$ is the solution of the planar growth problem of a precipitate at fixed composition:

```math

\begin{align}
\sqrt{\pi}\,\lambda\, e^{\lambda^2}\,\mathrm{erfc}(\lambda) = \frac{c_m - c_\alpha}{c_\beta - c_\alpha}
\end{align}

```

i.e. $`\alpha_1 = 0.07347`$ ($`0.073`$ with Zener's approximation used in the paper).

### __Initial condition__

The plate occupies $`x < x_0`$, with a diffuse interface. The chemical potential is $`\mu_m`$ in the matrix, i.e. the concentration $`c_m`$, and zero in the plate, i.e. the concentration $`c_\beta`$:

```math

\begin{align}
\eta_\alpha &= \frac{1}{2}\left(1 + \tanh\frac{x - x_0}{\sqrt{2}}\right),
\qquad
\eta_\beta = 1 - \eta_\alpha,
\qquad
\mu = \mu_m\,\eta_\alpha,
\qquad
\mu_m = V_a k_\alpha\left(c_m - c_\alpha\right) = 0.5
\end{align}

```

<figure markdown="span">
    ![plate_ic](img/plate_ic.png){  width=600px}
    <figcaption>Figure 1: initial condition near the plate (the domain extends up to x = 5000)
    </figcaption>
</figure>

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `mbar` | height of the multi-well potential | $`m`$ | $`1`$ |
| `g_ab` | interaction parameter | $`\gamma`$ | $`1.5`$ |
| `kappa` | gradient energy coefficient | $`\kappa`$ | $`1`$ |
| `mobility` | Allen-Cahn mobility | $`L`$ | $`1`$ |
| `Va` | atomic volume | $`V_a`$ | $`1`$ |
| `ka`, `kb` | curvatures of the free energies | $`k_\alpha`$, $`k_\beta`$ | $`10`$ |
| `ca`, `cb` | equilibrium concentrations | $`c_\alpha`$, $`c_\beta`$ | $`0.1`$, $`0.9`$ |
| `diffusivity` | diffusion coefficient | $`D`$ | $`1`$ |
| - | initial concentration of the matrix | $`c_m`$ | $`0.15`$ |
| - | initial half-thickness of the plate | $`x_0`$ | $`100`$ |

### __Boundary conditions__

Neumann boundary conditions are prescribed on both ends of the domain: $`x = 0`$ is the symmetry plane of the plate.

```math

\begin{align} 
{\bf{n}} \cdot \kappa\nabla \eta_i&=0 \text{ on }\partial\Omega
\\[6pt]
{\bf{n}} \cdot D\chi\nabla \mu&=0 \text{ on }\partial\Omega
\end{align}

```

### __Numerical scheme__

- Monolithic scheme (default): all the variables in the same Newton iterations ([`GrandPotentialTimeDerivative`](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#grand-potential)), implicit Euler or [conservative BDF2](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#grand-potential-bdf2) (option `-mbdf2`); Newton solver (relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-14}`$) with the stop at the [round-off floor of the residual](../../../../Documentation/User/Solvers/index.md#nl-solvers), HYPRE_GMRES preconditioned by HYPRE_BOOMER_AMG
- Staged scheme (option `-staged`): order parameters (BDF2), then chemical potential (implicit Euler)
- Time integration over the interval $`t\in[0,10^6]`$, with an [adaptive time step](../../../../Documentation/User/MultiPhysicsCouplingScheme/Time/index.md) from $`\delta t = 1`$ up to $`\delta t = 10^3`$
- Spatial discretization: uniform grid of $`5000`$ segments ($`\delta x = 1`$)

!!! note "Non-regression tests"
    The CI runs a short simulation ($`t\in[0,10^3]`$, $`\delta t \le 100`$) with the implicit Euler and the conservative BDF2 schemes. The integrals of $`\eta_\beta`$ and of $`\mu`$ are compared with the reference results (relative tolerance $`10^{-6}`$), and the inventory of the solute $`\int_\Omega\rho`$ must be constant (relative drift below $`10^{-11}`$). The complete simulation with the conservative BDF2 scheme (about 200 s) is registered with the CMake option `FISSIONGAS_LONG_TESTS`: the growth constant must be within $`10^{-4}`$ of the exact value, and the relative drift of the inventory below $`10^{-11}`$.

### __Results__ 

The script `plate_growth.py` fits $`T = \alpha_1\sqrt{D}\sqrt{t} + b`$ on the end of the simulation (as in the paper) and compares $`\alpha_1`$ with the exact value. The script `check_inventory.py` gives the relative drift of the inventory of the solute:

```bash
python3 plate_growth.py Saves/PlateMono/time_specialized.csv
python3 check_inventory.py --column rho_integral --tolerance 1e-11 Saves/PlateMono/time_specialized.csv
```

| Time scheme | $`\alpha_1`$ | Relative drift of the inventory |
|------|----------------|------|
| Implicit Euler | $`0.07348 \pm 1.2\times10^{-6}`$ | below $`10^{-11}`$ |
| Conservative BDF2 | $`0.07347 \pm 1.2\times10^{-6}`$ | $`1.5\times10^{-13}`$ |
| Exact | $`0.07347`$ | - |

: Table 1 - Growth constant of the plate and conservation of the solute

The growth constant agrees with the exact value. The error of the conservative BDF2 scheme is about five times smaller than the one of the implicit Euler scheme. With both schemes, the inventory of the solute is conserved exactly by the time scheme, up to the round-off errors.

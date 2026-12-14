
# **Example 3: two intergranular bubbles in a bicrystal**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test1/main.cpp)
- Python file to generate the coefficients: [generate_coefficients.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/generate_coefficients.py)
- Reference results for comparison: [op_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test1/ref/op_time_specialized.csv), [mug_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test1/ref/mug_time_specialized.csv), [mono_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test1/ref/mono_time_specialized.csv)


### __Statement of the problem__ 

This test is a two-bubble variant of the phase-field simulation at 1800 K of Kim et al.[@kim2022modeling]: two gas bubbles lie on the boundary between two grains of UO$`_2`$. Vacancies and gas atoms are produced by the fission in the grains, diffuse and are absorbed by the bubbles, which grow.

The domain $`\Omega`$ is a square $`[0,6000]\times[0,6000]`$ (lengths in nm). The unknowns are the order parameters $`\eta_1`$, $`\eta_2`$ of the two grains and $`\eta_b`$ of the bubbles, and the chemical potentials $`\mu_v`$ of the vacancies and $`\mu_g`$ of the gas atoms. They follow the grand-potential model[@aagesen2018grand][@aagesen2019phase]:

```math

\begin{align}
\frac{\partial \eta_i}{\partial t}&= -L\left(\frac{\partial \omega}{\partial \eta_i} - \kappa\Delta\eta_i\right) \text{ in }\Omega, \qquad i\in\{1, \dots, N, b\}
\\[6pt]
\frac{\partial \rho_s}{\partial t}&= \nabla\cdot\left(D\chi_s\nabla\mu_s\right) + s_s\,h_m \text{ in }\Omega, \qquad s\in\{v, g\}
\end{align}

```

where $`N = 2`$ is the number of grains, $`\omega`$ the grand-potential density, $`\rho_s = -\partial\omega/\partial\mu_s`$ the density of the species $`s`$, $`\chi_s = \partial\rho_s/\partial\mu_s`$ its susceptibility and $`s_s`$ its production rate, restricted to the grains. The grand-potential density reads:

```math

\begin{align}
\omega &= m\left[\sum_{i}\left(\frac{\eta_i^4}{4} - \frac{\eta_i^2}{2}\right) + \gamma_{mm}\sum_{i<j\le N}\eta_i^2\eta_j^2 + \gamma_{mb}\,\eta_b^2\sum_{i\le N}\eta_i^2 + \frac{1}{4}\right] + h_m\,\omega_m + h_b\,\omega_b
\\[6pt]
\omega_p &= \sum_{s\in\{v, g\}}\left(-\frac{\mu_s^2}{2V_a^2k^p} - \frac{\mu_s\,c_s^{p,eq}}{V_a}\right), \qquad p\in\{m, b\}
\end{align}

```

with the interpolation functions of the matrix (the grains) and of the bubbles:

```math

\begin{align}
h_m = \frac{\sum_{i\le N}\eta_i^2}{\sum_{i}\eta_i^2 + \varepsilon},
\qquad
h_b = \frac{\eta_b^2}{\sum_{i}\eta_i^2 + \varepsilon}
\end{align}

```

$`\varepsilon = 10^{-12}`$ avoids the division by zero. The density and the susceptibility of each species are:

```math

\begin{align}
\rho_s = \chi\,\mu_s + \frac{h_m c_s^{m,eq} + h_b c_s^{b,eq}}{V_a},
\qquad
\chi = \frac{h_m}{V_a^2k^m} + \frac{h_b}{V_a^2k^b}
\end{align}

```

The script `generate_coefficients.py` writes, at the configuration of the test, the JSON file of these coefficients for any number of grains (option `-ng`), with the parameters of Kim et al. (option `--preset kim`).

The model is solved with two schemes:

=== "Staged scheme (default)"

    Three problems are solved in sequence at each time step: the order parameters (`AllenCahn` integrator), then $`\mu_v`$, then $`\mu_g`$. Each problem sees the unknowns of the other ones as auxiliary variables. The equation of each species is written for its chemical potential. Since $`\rho_s`$ depends on $`\mu_s`$ and on the order parameters, the chain rule gives:

    ```math

    \begin{align}
    \frac{\partial \rho_s}{\partial t} &= \chi\,\frac{\partial \mu_s}{\partial t} + \sum_{i}\frac{\partial\rho_s}{\partial\eta_i}\frac{\partial\eta_i}{\partial t}
    \end{align}

    ```

    and, injected in equation (2):

    ```math

    \begin{align}
    \chi\,\frac{\partial \mu_s}{\partial t} &= \nabla\cdot\left(D\chi\nabla\mu_s\right) - \sum_{i}\frac{\partial\rho_s}{\partial\eta_i}\frac{\partial\eta_i}{\partial t} + s_s\,h_m
    \end{align}

    ```

    | Term | Integrator | Coefficient |
    | --- | --- | --- |
    | $`\chi\,\partial\mu_s/\partial t`$ | `MassTimeDerivative` | `Susceptibility` $`\chi`$ (implicit) |
    | $`\nabla\cdot(D\chi\nabla\mu_s)`$ | `Fick` | `Diffusivity` $`D\chi`$ (implicit) |
    | $`\sum_i\partial_{\eta_i}\rho_s\,\partial_t\eta_i`$ | `PhaseChangeSource` | `Density` $`\rho_s`$ (explicit) |
    | $`s_s\,h_m`$ | `SourceTerm` | `SourceTerm` $`s_s h_m`$ (explicit) |

    : Table 1 - integrators of the equation of each species in the staged scheme

    Equations (2) and (8) are the same equation, written for $`\rho_s`$ or for $`\mu_s`$: the two schemes solve the same problem.

    With an explicit density, the sum of the first two terms is exactly the time variation of $`\rho_s`$ over the time step: the inventory of each species only varies through the production.

=== "Monolithic scheme"

    All the unknowns are solved in the same Newton iterations (option `-mono`, with the fully implicit free energy `-fi`), with the [`GrandPotentialTimeDerivative`](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#grand-potential) integrator, which discretizes the time derivative of $`\rho_s`$ in equation (2): implicit Euler, or conservative BDF2 (option `-mbdf2`). The inventory of each species only varies through the production, by construction of the time scheme.

### __Initial condition__

The grain boundary is the line $`x = 3000`$. Two bubbles of radius $`R`$ are centered on it, at a distance $`d`$ from each other, with diffuse interfaces of width $`w`$:

```math

\begin{align}
\eta_b &= p\left(R - \sqrt{(x - 3000)^2 + \delta_y^2}\right),
\qquad
p(\xi) = \frac{1}{2}\left(1 + \tanh\frac{2\xi}{w}\right)
\\[6pt]
\eta_1 &= \left(1 - \eta_b\right)p\left(3000 - x\right),
\qquad
\eta_2 = \left(1 - \eta_b\right)p\left(x - 3000\right)
\end{align}

```

where $`\delta_y`$ is the distance along $`y`$ to the nearest center, $`y = 2100`$ or $`y = 3900`$, periodic images included. The chemical potentials are initially zero: each phase is at its equilibrium composition.

<figure markdown="span">
    ![bicrystal_ic](img/bicrystal_ic.png){  width=1000px}
    <figcaption>Figure 1: initial condition of the order parameters
    </figcaption>
</figure>

### **Parameters used for the test**

Lengths are in nm and times in units of $`0.1`$ s.

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `mbar` | height of the multi-well potential | $`m`$ | $`2.9296875\times10^{-4}`$ |
| `gmm` | interaction parameter between two grains | $`\gamma_{mm}`$ | $`1.5`$ |
| `gmb` | interaction parameter between a grain and the bubbles | $`\gamma_{mb}`$ | $`0.922`$ |
| `kappa` | gradient energy coefficient | $`\kappa`$ | $`8.4375`$ |
| `Va` | atomic volume | $`V_a`$ | $`0.0409`$ |
| `kvm`, `kgm` | curvature of the free energies in the grains | $`k^m`$ | $`0.04015625`$ |
| `kvb`, `kgb` | curvature of the free energies in the bubbles | $`k^b`$ | $`1.40625`$ |
| `cvmeq`, `cgmeq` | equilibrium concentrations in the grains | $`c_v^{m,eq}`$, $`c_g^{m,eq}`$ | $`3.984\times10^{-9}`$ |
| `cvbeq` | equilibrium concentration of the vacancies in the bubbles | $`c_v^{b,eq}`$ | $`0.546`$ |
| `cgbeq` | equilibrium concentration of the gas in the bubbles | $`c_g^{b,eq}`$ | $`0.454`$ |
| `mobility` | Allen-Cahn mobility | $`L`$ | $`1.2544\times10^{-4}`$ |
| `diffusivity` | diffusion coefficient of both species | $`D`$ | $`0.23`$ |
| `gas_source` | production rate of the gas atoms | $`s_g`$ | $`2.725\times10^{-10}`$ |
| `vacancy_source` | production rate of the vacancies | $`s_v`$ | $`4\,s_g`$ |
| - | radius of the bubbles | $`R`$ | $`730`$ |
| - | distance between the centers of the bubbles | $`d`$ | $`1800`$ |
| - | width of the interfaces | $`w`$ | $`480`$ |

The production rate of the gas atoms corresponds to $`1.09\times10^{19}`$ fissions per m$`^3`$ and per s, with $`0.25`$ Xe atom per fission.

### __Boundary conditions__

The domain is periodic along the grain boundary ($`y`$ direction). Neumann boundary conditions are prescribed on the faces $`x = 0`$ and $`x = 6000`$:

```math

\begin{align} 
{\bf{n}} \cdot \kappa\nabla \eta_i&=0 \text{ on }x = 0 \text{ and } x = 6000
\\[6pt]
{\bf{n}} \cdot D\chi\nabla \mu_s&=0 \text{ on }x = 0 \text{ and } x = 6000
\end{align}

```

### __Numerical scheme__

- Time integration over the interval $`t\in[0,4\times10^7]`$, with a time step increasing with the time, $`\delta t = \min\left(\max\left(r\,t, \delta t_{min}\right), \delta t_{max}\right)`$, $`r = 0.12`$, $`\delta t_{min} = 1`$, $`\delta t_{max} = 10^5`$
- Spatial discretization: uniform grid of $`38\times38`$ quadrangles ($`\delta x \simeq 160`$ nm)
- Staged scheme: implicit Euler for each problem; Newton solver (relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-14}`$), HYPRE_GMRES preconditioned by HYPRE_ILU
- Monolithic scheme: Newton solver with the stop at the [round-off floor of the residual](../../../../Documentation/User/Solvers/index.md#nl-solvers), HYPRE_GMRES preconditioned by HYPRE_BOOMER_AMG

!!! note "Non-regression tests"
    The CI runs 10 time steps $`\delta t = 10`$ on 2 MPI processes. With the staged scheme, the integral and the average of the order parameters, and the inventory of the gas, are compared with the reference results (relative tolerance $`10^{-6}`$). With the monolithic scheme, the integral of $`\eta_b`$ and the inventories of both species are compared with the reference results (relative tolerance $`10^{-6}`$).

### __Results__ 

The staged and monolithic schemes give the same results to six significant digits. For this test, the monolithic scheme costs about three times more per time step than the staged scheme: the staged scheme is the better choice with the parameters of Kim et al., whose time steps remain small compared with the relaxation time of the order parameters.

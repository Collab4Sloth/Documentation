
# **Example 1: relaxation of a particle on a grain boundary**

### __Files__ 

- Multi-well model: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0/main.cpp), [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0/coefficients.json)
- Grand-potential model: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0gp/main.cpp), [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0gp/coefficients.json)
- Reference results for comparison: [time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0gp/ref/time_specialized.csv), [bdf2_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0gp/ref/bdf2_time_specialized.csv)
- Python file for the measurement of the dihedral angle: [dihedral_angle.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test0gp/dihedral_angle.py)


### __Statement of the problem__ 

This test reproduces the morphology relaxation of the section III.A of Aagesen et al.[@aagesen2018grand]: a particle of the phase $`\alpha`$ lies on the boundary between two grains $`\beta_1`$ and $`\beta_2`$ of the phase $`\beta`$. The particle relaxes towards a lens whose shape is given by the balance of the interface energies at the triple junctions (Young's equation).

The domain $`\Omega`$ is a square $`[0,40]\times[0,40]`$. The three order parameters $`\eta_\alpha`$, $`\eta_{\beta_1}`$ and $`\eta_{\beta_2}`$ follow Allen-Cahn equations. The test is run with two models.

=== "Multi-well model"

    ```math

    \begin{align}
    \frac{\partial \eta_i}{\partial t}&= -L\left(\frac{\partial f_0}{\partial \eta_i} - \kappa\Delta\eta_i\right) \text{ in }\Omega, \qquad i\in\{\alpha, \beta_1, \beta_2\}
    \end{align}

    ```

    where $`f_0`$ is the multi-well potential:

    ```math

    \begin{align}
    f_0 &= m\left[\sum_{i}\left(\frac{\eta_i^4}{4} - \frac{\eta_i^2}{2}\right) + \gamma_{\alpha\beta}\,\eta_\alpha^2\left(\eta_{\beta_1}^2 + \eta_{\beta_2}^2\right) + \gamma_{\beta\beta}\,\eta_{\beta_1}^2\eta_{\beta_2}^2 + \frac{1}{4}\right]
    \end{align}

    ```

=== "Grand-potential model"

    The order parameters are coupled with the chemical potential $`\mu`$ of a solute:

    ```math

    \begin{align}
    \frac{\partial \eta_i}{\partial t}&= -L\left(\frac{\partial \omega}{\partial \eta_i} - \kappa\Delta\eta_i\right) \text{ in }\Omega, \qquad i\in\{\alpha, \beta_1, \beta_2\}
    \\[6pt]
    \frac{\partial \rho}{\partial t}&= \nabla\cdot\left(D\chi\nabla\mu\right) \text{ in }\Omega
    \end{align}

    ```

    where $`\omega`$ is the grand-potential density, $`\rho = -\partial\omega/\partial\mu`$ the density of the solute and $`\chi = \partial\rho/\partial\mu`$ its susceptibility:

    ```math

    \begin{align}
    \omega &= f_0 + h_\alpha\,\omega_\alpha(\mu) + h_\beta\,\omega_\beta(\mu),
    \qquad
    \omega_p(\mu) = -\frac{\mu^2}{2V_a^2k_p} - \frac{\mu\,c_p}{V_a}
    \\[6pt]
    \rho &= \left(\frac{h_\alpha}{V_a^2k_\alpha} + \frac{h_\beta}{V_a^2k_\beta}\right)\mu + \frac{h_\alpha c_\alpha + h_\beta c_\beta}{V_a}
    \end{align}

    ```

    with the parabolic free energies of the two phases (curvatures $`k_p`$, equilibrium concentrations $`c_p`$) and the interpolation functions:

    ```math

    \begin{align}
    h_\alpha = \frac{\eta_\alpha^2}{\eta_\alpha^2 + \eta_{\beta_1}^2 + \eta_{\beta_2}^2 + \varepsilon},
    \qquad
    h_\beta = \frac{\eta_{\beta_1}^2 + \eta_{\beta_2}^2}{\eta_\alpha^2 + \eta_{\beta_1}^2 + \eta_{\beta_2}^2 + \varepsilon}
    \end{align}

    ```

    $`\varepsilon = 10^{-12}`$ avoids the division by zero. $`f_0`$, $`\omega`$, $`\chi`$ and $`\rho`$ are defined in the JSON file.

With $`\gamma_{\alpha\beta} = 4.5`$ and $`\gamma_{\beta\beta} = 1.5`$, Young's equation gives a dihedral angle of the lens of $`135^\circ`$.

### __Initial condition__

The particle is a disk of radius $`r_0`$ centered on the horizontal grain boundary $`y = 20`$, with diffuse interfaces of width $`w`$:

```math

\begin{align}
\eta_\alpha &= \frac{1}{2}\left(1 - \tanh\frac{2(r - r_0)}{w}\right),
\qquad r = \sqrt{(x - 20)^2 + (y - 20)^2}
\\[6pt]
\eta_{\beta_1} &= \left(1 - \eta_\alpha\right)\frac{1}{2}\left(1 - \tanh\frac{2(y - 20)}{w}\right),
\qquad
\eta_{\beta_2} = \left(1 - \eta_\alpha\right)\frac{1}{2}\left(1 + \tanh\frac{2(y - 20)}{w}\right)
\end{align}

```

With the grand-potential model, the chemical potential is initially zero: the concentration of each phase is its equilibrium concentration.

<figure markdown="span">
    ![particle_ic](img/particle_ic.png){  width=1000px}
    <figcaption>Figure 1: initial condition of the order parameters
    </figcaption>
</figure>

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `mbar` | height of the multi-well potential | $`m`$ | $`1`$ |
| `g_ab` | interaction parameter $`\alpha`$-$`\beta`$ | $`\gamma_{\alpha\beta}`$ | $`4.5`$ |
| `g_bb` | interaction parameter $`\beta`$-$`\beta`$ | $`\gamma_{\beta\beta}`$ | $`1.5`$ |
| `kappa` | gradient energy coefficient | $`\kappa`$ | $`1`$ |
| `mobility` | Allen-Cahn mobility | $`L`$ | $`1`$ |
| - | initial radius of the particle | $`r_0`$ | $`10`$ |
| - | initial width of the interfaces | $`w`$ | $`4`$ |
| `Va` | atomic volume (grand-potential model) | $`V_a`$ | $`1`$ |
| `ka`, `kb` | curvatures of the free energies (grand-potential model) | $`k_\alpha`$, $`k_\beta`$ | $`10`$ |
| `ca`, `cb` | equilibrium concentrations (grand-potential model) | $`c_\alpha`$, $`c_\beta`$ | $`0.1`$, $`0.9`$ |
| `diffusivity` | diffusion coefficient (grand-potential model) | $`D`$ | $`1`$ |

### __Boundary conditions__

Neumann boundary conditions are prescribed on the boundary of the domain:

```math

\begin{align} 
{\bf{n}} \cdot \kappa\nabla \eta_i&=0 \text{ on }\partial\Omega
\\[6pt]
{\bf{n}} \cdot D\chi\nabla \mu&=0 \text{ on }\partial\Omega
\end{align}

```

### __Numerical scheme__

=== "Multi-well model"

    - Time integration: implicit Euler over the interval $`t\in[0,100]`$ with a time-step $`\delta t=1`$
    - Spatial discretization: uniform grid of $`80\times80`$ quadrangles ($`\delta x = 0.5`$)
    - Newton solver: relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-14}`$
    - Iterative solver: HYPRE_GMRES 
    - Preconditioner: HYPRE_ILU

=== "Grand-potential model"

    - Monolithic scheme (default): all the variables in the same Newton iterations ([`GrandPotentialTimeDerivative`](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#grand-potential)), implicit Euler or conservative BDF2 (option `-mbdf2`); Newton solver with the stop at the [round-off floor of the residual](../../../../Documentation/User/Solvers/index.md#nl-solvers), HYPRE_GMRES preconditioned by HYPRE_BOOMER_AMG
    - Staged scheme (option `-staged`): order parameters (BDF2), then chemical potential (implicit Euler); Newton solver, HYPRE_GMRES preconditioned by HYPRE_ILU
    - Time integration over the interval $`t\in[0,100]`$, with an [adaptive time step](../../../../Documentation/User/MultiPhysicsCouplingScheme/Time/index.md) from $`\delta t = 0.01`$ up to $`\delta t = 2`$: it is multiplied by $`1.25`$ when Newton converges in 4 iterations or less, divided by $`1.25`$ from 6 iterations, and halved after a rejected time step
    - Spatial discretization: uniform grid of $`80\times80`$ quadrangles ($`\delta x = 0.5`$)

!!! note "Non-regression tests"
    The CI runs a short simulation ($`t\in[0,3]`$, $`\delta t = 1`$) of each model. With the grand-potential model, the integrals of the order parameters and of the chemical potential are compared with the reference results (relative tolerance $`10^{-6}`$), with the implicit Euler and the conservative BDF2 schemes, and the inventory of the solute $`\int_\Omega\rho`$ must be constant (relative drift below $`10^{-11}`$, script [check_inventory.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/check_inventory.py)).

### __Results__ 

The script `dihedral_angle.py` reads the ParaView outputs and measures the dihedral angle of the lens at each saved time. The tangents of the interfaces at the two triple junctions are given by circles fitted on the interfaces $`\eta_i = \eta_j`$, outside the diffuse core of the junction. The script also gives the measurement of the paper, from the thickness $`S`$ and the length $`L`$ of the lens: $`\varphi = 4\arctan(S/L)`$.

```bash
python3 dihedral_angle.py -f Saves/Morphology
```

The relaxation is slow: with the default final time $`t = 100`$, the angle of the particle is still $`159.8^\circ`$. Figure 2 shows the angles measured up to $`t \simeq 4000`$, with the monolithic scheme and $`\delta t \le 20`$:

```bash
mpirun -np 2 ./FissionGas2Dtest0gp -mono -t 4000 -dtmax 20
python3 dihedral_angle.py -f Saves/Morphology
```

<figure markdown="span">
    ![dihedral_angle](img/dihedral_angle.png){  width=1000px}
    <figcaption>Figure 2: grand-potential model, monolithic scheme. Left: angles at the triple junctions and measurement of the paper as a function of time (dashed lines: Young's equation); right: ratios of Young's equation
    </figcaption>
</figure>

The angles reach the values of Young's equation at $`t \simeq 3000`$, and the ratios $`\sin\theta_i/\sigma_{jk}`$ of Young's equation are then equal within $`1.2\,\%`$ (Table 2).

| Angle | Measured | Young's equation |
|------|----------------|------|
| $`\theta_\alpha`$ (particle) | $`134.3^\circ`$ | $`135^\circ`$ |
| $`\theta_{\beta_1} = \theta_{\beta_2}`$ (grains) | $`112.8^\circ`$ | $`112.5^\circ`$ |
| $`4\arctan(S/L)`$ (measurement of the paper) | $`136.1 \pm 6.0^\circ`$ | $`135^\circ`$ |

: Table 2 - Angles of the lens at $`t \simeq 3989`$

The paper reports $`131.6 \pm 6.3^\circ`$ with its measurement.

The monolithic scheme is more robust than the staged scheme. With the implicit Euler scheme and a constant time step $`\delta t = 0.2`$ (option `-noadapt`), the staged scheme (`-staged -euler`) diverges at the eleventh time step, whereas the monolithic scheme converges. With the adaptive time step, the monolithic scheme reaches the maximal time step, whereas the time step of the staged scheme remains between $`0.04`$ and $`0.1`$. In both cases, the inventory of the solute is conserved up to the round-off errors.

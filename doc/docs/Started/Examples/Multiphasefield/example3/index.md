
# **Example 3: Ostwald ripening**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/ostwald/test2/main.cpp). The same file is used by the uniform test (`test2`) and by the test with Adaptive Mesh Refinement (`test2_amr`, option `--amr`); the numerical parameters can be changed with command-line options (`./Ostwald2Dtest2 --help`).
- Reference results for comparison (regression tests, $`t\in[0,0.1]`$): [test2/ref](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/ostwald/test2/ref) and [test2_amr/ref](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/ostwald/test2_amr/ref)
- MOOSE reference results: listed in [pfhub_references.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/ostwald/test2/ref/pfhub_references.json). They are not stored in the SLOTH repository and are downloaded on demand with `python3 fetch_references.py -m ref/pfhub_references.json` (source: NIST PFHub).


### __Statement of the problem__ 

This test corresponds to the 2D simulation of Ostwald ripening proposed on [PFhub](https://pages.nist.gov/pfhub/benchmarks/benchmark2.ipynb/) (benchmark 2a: square domain with periodic boundary conditions) [@jokisaari2017benchmark].

A conserved concentration $`c`$ and four non-conserved order parameters $`\eta_i`$, $`i=1,\dots,4`$, are solved in the square $`\Omega=[0,200]\times[0,200]`$. The Cahn-Hilliard equation for $`c`$ and the Allen-Cahn equations for $`\eta_i`$ are coupled with a partitioned algorithm:

```math

\begin{align}
\frac{\partial c}{\partial t}&= \nabla\cdot\left(M\nabla \mu\right) \text{ in }\Omega 
\\[6pt]    
\mu &= \frac{\partial f_{\mathrm{chem}}}{\partial c} - \kappa_c \Delta c \text{ in }\Omega 
\\[6pt]
\frac{\partial \eta_i}{\partial t}&= -L\left(\frac{\partial f_{\mathrm{chem}}}{\partial \eta_i} - \kappa_\eta \Delta \eta_i\right) \text{ in }\Omega 
\end{align}

```

with the chemical free energy density:

```math

\begin{align} 
f_{\mathrm{chem}}(c,\eta_1,\dots,\eta_4)&=f^\alpha(c)\left[1-h(\boldsymbol{\eta})\right] + f^\beta(c)\,h(\boldsymbol{\eta}) + w\,g(\boldsymbol{\eta})
\\[6pt]
f^\alpha(c)&=\rho^2\left(c-c_\alpha\right)^2, \quad f^\beta(c)=\rho^2\left(c_\beta-c\right)^2
\\[6pt]
h(\boldsymbol{\eta})&=\sum_{i=1}^{4}\eta_i^3\left(6\eta_i^2-15\eta_i+10\right)
\\[6pt]
g(\boldsymbol{\eta})&=\sum_{i=1}^{4}\left[\eta_i^2\left(1-\eta_i\right)^2\right]+\alpha\sum_{i=1}^{4}\sum_{j\neq i}\eta_i^2\eta_j^2
\end{align}

```

### __Initial condition__

```math
\begin{aligned}
c(x,y) = c_0+\epsilon\Big[&\cos(0.105x)\cos(0.11y)+\left(\cos(0.13x)\cos(0.087y)\right)^2 \\
&+\cos(0.025x-0.15y)\cos(0.07x-0.02y)\Big]
\end{aligned}
```

```math
\begin{aligned}
\eta_i(x,y) = \epsilon_\eta\Big\{&\cos\left(0.01ix-4\right)\cos\left((0.007+0.01i)y\right) \\
&+\cos\left((0.11+0.01i)x\right)\cos\left((0.11+0.01i)y\right) \\
&+\psi\Big[\cos\left((0.046+0.001i)x+(0.0405+0.001i)y\right) \\
&\qquad\;\cos\left((0.031+0.001i)x-(0.004+0.001i)y\right)\Big]^2\Big\}^2
\end{aligned}
```

with $`c_0=0.5`$, $`\epsilon=0.05`$, $`\epsilon_\eta=0.1`$ and $`\psi=1.5`$.

### **Parameters used for the test**

   | Description                          | Symbol                | Value     |
   | ------------------------------------ | --------------------- | --------- |
   | mobility coefficient (CH)            | $`M`$                 | $`5`$     |
   | mobility coefficient (AC)            | $`L`$                 | $`5`$     |
   | energy gradient coefficient (CH)     | $`\kappa_c`$          | $`3`$     |
   | energy gradient coefficient (AC)     | $`\kappa_\eta`$       | $`3`$     |
   | equilibrium concentrations           | $`c_\alpha, c_\beta`$ | $`0.3, 0.7`$ |
   | bulk free energy coefficient         | $`\rho^2`$            | $`2`$     |
   | double-well height                   | $`w`$                 | $`1`$     |
   | grain interaction coefficient        | $`\alpha`$            | $`5`$     |

### __Boundary conditions__

Periodic boundary conditions are prescribed on the boundary of the domain.

### __Numerical scheme__

- Spatial discretization, with $`\mathcal{Q}_1`$ finite elements:
    - uniform grid with $`N=200`$ elements in each spatial direction ($`h=1`$),
    - Adaptive Mesh Refinement: $`50\times 50`$ elements and $`2`$ levels of refinement (same finest element size as the uniform grid), Kelly error estimator, mesh rebalanced between the MPI processes after each refinement.
- Time integration: BDF2 with an adaptive time-step, as the MOOSE reference simulations. Initial time-step $`\delta t=10^{-2}`$, $`\delta t\in[10^{-4},\delta t_{\max}]`$. The time-step grows by $`5\,\%`$ when the Newton solvers converge in at most $`4`$ iterations, and is divided by $`2`$ when they need at least $`10`$ iterations or diverge (residual larger than $`100`$ times the initial residual).
- Newton solver: relative tolerance $`10^{-8}`$, absolute tolerance $`10^{-10}`$

For the continuous integration, the simulations are stopped at $`t=0.1`$. The long simulations up to $`t=10^4`$ ($`\delta t_{\max}=10`$, $`20`$ and $`40`$ on the uniform grid, $`\delta t_{\max}=10`$ with AMR) are registered with CTest with the CMake option `OSTWALD_LONG_TESTS=ON` (`ctest -L LONG`, 4 MPI processes for each simulation).

### __Results__ 

Figure 1 compares the time evolution of the total free energy with the MOOSE results submitted to PFHub [@jokisaari2017benchmark] (BDF2, AMR, adaptive time-step driven by the number of nonlinear iterations, `moose_2a_ia`, or by the variation of the solution, `moose_2a_sta`).

<figure markdown="span">
    ![Ostwald](img/ostwald_moose.png){  width=500px}
    <figcaption>Figure 1: time evolution of the total free energy, comparison with MOOSE
    </figcaption>
</figure>

| Time | $`\delta t_{\max}=10`$ | $`\delta t_{\max}=20`$ | $`\delta t_{\max}=40`$ | AMR, $`\delta t_{\max}=10`$ | MOOSE |
| ---- | ---- | ---- | ---- | ---- | ---- |
| $`100`$ | $`975.9`$ | $`975.9`$ | $`975.9`$ | $`975.9`$ | $`916.3`$ |
| $`1000`$ | $`645.3`$ | $`645.3`$ | $`645.3`$ | $`645.3`$ | $`647.1`$ |
| $`10000`$ | $`327.7`$ | $`327.7`$ | $`327.8`$ | $`327.8`$ | $`328.6`$ |
| Time-steps | $`1207`$ | $`777`$ | $`559`$ | $`1299`$ | $`205`$ |

The free energy does not depend on $`\delta t_{\max}`$ up to $`t=1000`$, and the final free energy is the same for all the simulations: the results are converged in time in terms of energy. 
Between these two times, the disappearance of a grain occurs slightly earlier for larger $`\delta t_{\max}`$, which shifts the energy drop in time without changing the final state. The results are consistent with the MOOSE reference results, and the uniform grid and the AMR give the same results.

The MOOSE simulations need fewer time-steps because of a different adaptive time-step strategy. With AMR, the mean number of degrees of freedom for $`(c,\mu)`$ is divided by $`2.4`$ compared with the uniform grid (33 300 against 80 000).

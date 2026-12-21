
# **Example 3: spinodal decomposition**


!!! tip "Step-by-step tutorial"
    The input file of this example is built line by line in the tutorial [Spinodal Decomposition, Step by Step](../../../HowTo/Tutorials/Benchmarks/Spinodal/index.md) (also available as slides).

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test2/main.cpp). The same file is used by the uniform test (`test2`) and by the test with Adaptive Mesh Refinement (`test2_amr`, option `--amr`); the time scheme and the time-step control are chosen with command-line options (`./CahnHilliard2Dtest2 --help`).
- Reference results for comparison (regression tests, $`t\in[0,1]`$): [ref](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test2/ref)
- PFHub reference results: listed in [pfhub_references.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test2/ref/pfhub_references.json). They are not stored in the SLOTH repository and are downloaded on demand with `python3 fetch_references.py -m ref/pfhub_references.json` (source: NIST PFHub).



### __Statement of the problem__ 

This test corresponds to the 2D simulation of spinodal decomposition proposed on [PFhub](https://pages.nist.gov/pfhub/benchmarks/benchmark1.ipynb/). 
For a version of the test using AMR, see the [dedicated tutorial](../../../../Started/HowTo/Tutorials/AMR/index.md).

The domain $`\Omega`$ is a square $`[0,200]\times[0,200]`$

```math

\begin{align}
\frac{\partial \phi}{\partial t}&= M\Delta \mu \text{ in }\Omega 
\\[6pt]    
\mu &= F'(\phi) - \lambda \Delta \phi \text{ in }\Omega 
\end{align}

```

where $`\phi`$ is the phase indicator, $`\mu`$ the generalized chemical potential and $`F'`$ the derivative against $`\phi`$ of the potential $`F`$ defined by:

```math

\begin{align} 
F(\phi)&=\omega(\phi - 0.3)^2 (0.7 - \phi)^2.
\end{align}

```

### __Initial condition__

The initial condition is defined by:

```math

    \phi = 0.5 + 0.01  \left[\cos(0.105x)\cos(0.11y) +(\cos(0.13x)\cos(0.087y))^2+ \cos(0.025x - 0.15y)\cos(0.07x - 0.02y)\right]

```

<figure markdown="span">
    ![SpinodalDecomposition](img/spinodal_ic.jpg){  width=400px}
    <figcaption>Figure 1: initial state 
    </figcaption>
</figure>

### **Parameters used for the test**
    
For this test, the following parameters are considered:

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `mob` | mobility coefficient               | $`M_\phi`$   | $`5.0`$                     |
    | `lambda` | energy gradient coefficient        | $`\lambda`$  | $`2.0`$ |
    | `omega` | depth of the double-well potential | $`\omega`$   | $`5.0`$     |

### __Boundary conditions__

Neumann boundary conditions are prescribed on the boundary of the domain:

```math

\begin{align} 
{\bf{n}} \cdot{} \lambda \nabla \phi&=0 \text{ on }\partial\Omega

\\[6pt]

{\bf{n}} \cdot{} \lambda \nabla \mu&=0 \text{ on }\partial\Omega
\end{align}
```

### __Numerical scheme__

- Spatial discretization: uniform grid with $`N=100`$ elements in each spatial direction ($`h=2`$), with $`\mathcal{Q}_1`$ finite elements (20402 degrees of freedom for $`(\phi,\mu)`$)
- Time integration, three schemes are compared:
    - Implicit Euler with an adaptive time-step,
    - BDF2 with an adaptive time-step,
    - Explicit Euler with a constant time-step $`\delta t=10^{-2}`$, below the stability limit of the scheme.
- Adaptive time-step: initial time-step $`\delta t=0.1`$, $`\delta t\in[0.1,20]`$. The time-step is multiplied by $`1.25`$ when the Newton solver converges in at most $`5`$ iterations and divided by $`2`$ when it needs at least $`10`$ iterations.
- Newton solver (implicit schemes): relative tolerance $`10^{-8}`$, absolute tolerance $`10^{-11}`$

For the continuous integration, the three simulations are stopped at $`t=1`$. The long simulations up to $`t=10^4`$, compared below with the PFHub results, are registered with CTest with the CMake option `SPINODAL_LONG_TESTS=ON` (`ctest -L LONG`, 4 MPI processes for each simulation).


### __Results__ 

The average value of $`\phi`$ is an available ouput of the simulation (see the file `time_specialized.csv`). It is defined by:

```math

\dfrac{1}{|\Omega|}\displaystyle\int_{\Omega} \phi dv 

```

For this test, the computed average value should remain constant over time.

The figure 2 shows the spinodal decomposition, with a final simulation time set to $`10000`$. 

<figure markdown="span">
    ![SpinodalDecomposition](img/spinodal.gif){  width=400px}
    <figcaption>Figure 2 : spinodal decomposition
    </figcaption>
</figure>

Figure 3 shows the time evolution of the normalized free-energy density, with snapshots taken at $`100`$, $`1000`$ and $`10000`$ s.

<figure markdown="span">
    ![SpinodalDecomposition](img/energy.png){  width=400px}
    <figcaption>Figure 3 : time evolution of the normalized density of free energy
    </figcaption>
</figure>


### __Comparison with the PFHub results__

Figure 4 compares the time evolution of the total free energy computed with the three time schemes with results submitted to PFHub for this benchmark (variant 1b, square domain with no-flux boundary conditions): MOOSE (BDF2 with an adaptive time-step and AMR, [@jokisaari2017benchmark]), FEniCS and MEMPHIS (explicit Euler).

<figure markdown="span">
    ![SpinodalDecomposition](img/spinodal_pfhub.png){  width=500px}
    <figcaption>Figure 4 : time evolution of the total free energy, comparison with PFHub results
    </figcaption>
</figure>

| Time | Implicit Euler | BDF2 | Explicit Euler | MOOSE | MEMPHIS | FEniCS |
| ---- | -------------- | ---- | -------------- | ----- | ------- | ------ |
| $`100`$ | $`128.7`$ | $`129.0`$ | $`131.3`$ | $`131.6`$ | $`128.1`$ | $`133.6`$ |
| $`1000`$ | $`74.8`$ | $`74.6`$ | $`75.6`$ | $`72.4`$ | $`72.8`$ | $`75.0`$ |
| $`10000`$ | $`35.1`$ | $`39.3`$ | $`39.9`$ | $`36.4`$ | $`38.6`$ | $`34.9`$ |

The three time schemes give the same evolution of the free energy and lie within the results of the PFHub codes. At late times, the differences between all the results come from the coarsening path (disappearance of domains), which is sensitive to small perturbations.
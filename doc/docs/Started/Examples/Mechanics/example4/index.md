
# **Example 4: homogeneous damage of a bar under uniaxial tension**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test2/main.cpp)
- JSON file to define the coefficients and the loading: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test2/coefficients.json)
- Python file for verification: [plot_results.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test2/plot_results.py)


### __Statement of the problem__ 

This test corresponds to a 2D simulation of a bar pulled along $`x`$ with a free lateral side, made of a material described by a phase-field model of brittle fracture. The stress is uniaxial and all the fields are uniform: the damage grows homogeneously, the stress reaches a peak and softens. This homogeneous response of gradient damage models is known analytically[@pham2011gradient] [@bourdin2008variational]: the damage and the stress are explicit functions of the imposed strain, given in the Results section. The test checks the coupling between the mechanics, the tensile elastic energy, its history and the damage equation, without any spatial approximation: the fields are uniform (strains, damage) or linear (displacements), hence exactly represented by $`\mathcal{Q}_1`$ elements. The 1D solution of Pham et al. is written here for the 2D hybrid model with the spectral split, in plane strain.

The domain $`\Omega`$ is a rectangle $`[0,1]\times[0,0.1]`$

```math

\begin{align}
-\nabla\cdot\left(\left((1-d)^2+k\right)\mathbb{C}:\boldsymbol{\varepsilon}\right)&=\mathbf{0} \text{ in }\Omega
\\[6pt]
\mathcal{H}&=\max_{\tau\leq t}\psi^+\left(\boldsymbol{\varepsilon}(\tau)\right) \text{ in }\Omega
\\[6pt]
\frac{\partial f}{\partial d}-\nabla\cdot\frac{\partial f}{\partial\nabla d}&=0 \text{ in }\Omega
\end{align}

```

where $`d`$ is the damage, $`k`$ a residual stiffness, $`\psi^+`$ the tensile part of the elastic energy density, $`\mathcal{H}`$ its history and $`f`$ the variational energy density of the AT2 model:

```math

\begin{align}
f(d,\nabla d;\mathcal{H})&=\frac{G_c}{2l_c}\left(d^2+l_c^2|\nabla d|^2\right)+(1-d)^2\mathcal{H}
\\[6pt]
\psi^+(\boldsymbol{\varepsilon})&=\frac{\lambda}{2}\langle\mathrm{tr}\,\boldsymbol{\varepsilon}\rangle_+^2+\mu\sum_i\langle\varepsilon_i\rangle_+^2
\end{align}

```

with $`G_c`$ the fracture toughness, $`l_c`$ the regularization length, $`\varepsilon_i`$ the principal strains and $`\langle\cdot\rangle_+`$ the positive part. This is the hybrid model[@ambati2015review]: the stress is degraded isotropically, while only the tensile energy (spectral split) drives the damage.

The model combines four problems, solved using a one way coupling scheme:

1. damage $`d`$, steady Allen-Cahn equation (`AllenCahn` integrator with the mobility $`M=1`$, whose steady state is the stationarity of the crack energy), driven by the history of the previous step;
2. displacement $`(u_x,u_y)`$ (`LinearElasticity`), $`d`$ being an auxiliary variable of the problem;
3. nodal tensile elastic energy $`\psi^+`$ (`ElasticEnergy` integrator with the parameter `elastic_split` set to `spectral`);
4. history $`\mathcal{H}=\max(\mathcal{H},\psi^+)`$ (`ElasticEnergyHistory` property).

The energy density is defined in the JSON file as a variational coefficient, $`\mathcal{H}`$ (`H`) being an auxiliary variable:

```json
{
    "expression": "gcl*(d*d + lc**2*dot(grad(d),grad(d))) + (1-d)**2*H",
    "variables": "d",
    "auxiliary_variables": "H",
    "constants": "(gcl:0.5),(lc:1.0)",
    "variational": true,
    "dimension": 2,
    "class_name": "CrackEnergyAT2",
    "outputfile": "HomogeneousBarCoefficients"
}
```

!!! tip "Coupling with MFEM-MGIS"
    The problems 2 and 3 will be provided by a mechanical behaviour of MFEM-MGIS:

    - the displacement problem (`LinearElasticity`), the degraded stress and the consistent tangent operator being computed by the behaviour, the damage $`d`$ being an external state variable;
    - the tensile elastic energy $`\psi^+`$ (spectral split), projected here by the `ElasticEnergy` integrator, will be an output of the behaviour.

    The damage equation remains a `SLOTH` problem; the history $`\mathcal{H}`$ may remain a `SLOTH` property or become an internal state variable of the behaviour.

### __Initial condition__

The material is sound and unloaded: $`d=0`$, $`\mathcal{H}=0`$ and $`\mathbf{u}=\mathbf{0}`$.

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `E0` | Young's modulus | $`E`$ | $`1`$ |
| `nu` | Poisson's ratio | $`\nu`$ | $`0.2`$ |
| `k` | residual stiffness | $`k`$ | $`10^{-6}`$ |
| `gcl` | fracture toughness over twice the regularization length ($`G_c=1`$) | $`G_c/(2l_c)`$ | $`0.5`$ |
| `lc` | regularization length | $`l_c`$ | $`1`$ |
| `rate` | loading rate: imposed displacement per unit pseudo-time | $`\dot{u}`$ | $`0.01`$ |

### __Boundary conditions__

The bar is pulled along $`x`$: the displacement is imposed on $`\Gamma_{left}`$ ($`x=0`$) and $`\Gamma_{right}`$ ($`x=1`$), $`\Gamma_{low}`$ ($`y=0`$) is a symmetry line and $`\Gamma_{up}`$ is free:

```math

\begin{align}
u_x&=0,\quad \sigma_{xy}=0 \text{ on }\Gamma_{left}
\\[6pt]
u_x&=\dot{u}\,t,\quad \sigma_{xy}=0 \text{ on }\Gamma_{right}
\\[6pt]
u_y&=0,\quad \sigma_{xy}=0 \text{ on }\Gamma_{low}
\\[6pt]
\boldsymbol{\sigma}\cdot\mathbf{n}&=\mathbf{0} \text{ on }\Gamma_{up}
\end{align}

```

where $`\dot{u}`$ is the loading rate (`rate`): the problem is quasi-static and the time $`t`$ is a pseudo-time counting the load steps, so that the right side is moved by $`\dot{u}\,\delta t=0.01`$ at each step and the strain is $`\varepsilon=\dot{u}t/L`$ with $`L=1`$. The imposed displacement is a JSON coefficient depending on time (`ImposedDisplacement`, expression `rate*t`). A Neumann boundary condition is prescribed for the damage:

```math

\begin{align}
{\bf{n}} \cdot{} \nabla d&=0 \text{ on }\partial\Omega
\end{align}

```

### __Numerical scheme__

- Time integration: 200 load steps ($`t\in[0,200]`$, $`\delta t=1`$), up to the strain $`\varepsilon=2`$, about 3.5 times the strain at the peak stress
- Spatial discretization: uniform grid of $`10\times2`$ quadrangles, $`\mathcal{Q}_1`$ elements
- Newton solver: relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-12}`$
- Iterative solver (mechanics): HYPRE_PCG
- Preconditioner (mechanics): HYPRE_BOOMER_AMG for systems

### __Results__ 

In uniaxial stress and plane strain, with the strain $`\varepsilon=\dot{u}t/L`$ along $`x`$ and a monotonic loading ($`\mathcal{H}=\psi^+`$), the homogeneous solution is:

```math

\begin{align}
\varepsilon_{yy}&=-\frac{\nu}{1-\nu}\,\varepsilon,
\qquad
\psi^+=a\,\varepsilon^2,
\qquad
a=\frac{\lambda}{2}\left(\frac{1-2\nu}{1-\nu}\right)^2+\mu
\\[6pt]
d&=\frac{2\mathcal{H}}{G_c/l_c+2\mathcal{H}},
\qquad
\sigma=\left((1-d)^2+k\right)E'\varepsilon,
\qquad
E'=\frac{E}{1-\nu^2}
\end{align}

```

The stress reaches its peak at $`\varepsilon_c=\sqrt{G_c/(6\,a\,l_c)}=0.580`$:

```math

\begin{align}
\sigma_c=\frac{9}{16}E'\varepsilon_c=0.340
\end{align}

```

Without the split ($`\psi^+=\frac{1}{2}E'\varepsilon^2`$), this is the 1D result of Pham et al., $`\sigma_c=\frac{3\sqrt{3}}{16}\sqrt{E'G_c/l_c}`$. In the staggered scheme, the damage of step $`n`$ uses the history of step $`n-1`$:

```math

\begin{align}
d_n=\frac{2\mathcal{H}_{n-1}}{G_c/l_c+2\mathcal{H}_{n-1}}
\end{align}

```

With this rule, $`d`$, $`\mathcal{H}`$, $`u_x`$ and $`u_y`$ are exact at every step up to the solver tolerances.

The fields of all the problems are written at every step in a single ParaView file in `Saves/Damage` (time parameter `vtk_unified`). The script `plot_results.py` (argument: build directory of the test) plots the damage and the stress against the strain with the analytical solution, and the errors of $`d`$, $`\mathcal{H}`$, $`\varepsilon_{xx}`$ and $`\varepsilon_{yy}`$. The figure 1 shows that:

- the damage, the history and the strains follow the analytical solution of the staggered scheme up to round-off errors ($`10^{-14}`$);
- the computed peak stress, $`0.346`$, is slightly above the peak of the continuous response, $`0.340`$: the damage lags one step behind the loading.

<figure markdown="span">
    ![homogeneous_bar](img/results.png){  width=1000px}
    <figcaption>Figure 1 : (a) damage and (b) stress against the strain, (c) errors with respect to the analytical solution of the staggered scheme
    </figcaption>
</figure>

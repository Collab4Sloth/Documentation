
# **Example 6: crack propagation under the surfing boundary condition**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test1/main.cpp)
- JSON file to define the coefficients, the loading and the initial crack: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test1/coefficients.json)
- Python file for verification: [plot_results.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test1/plot_results.py)


### __Statement of the problem__ 

This test uses the surfing boundary condition introduced by Hossain et al.[@hossain2014effective]: the mode I displacement field of a crack whose tip moves at a constant velocity $`v`$ is imposed on the whole boundary of a plate containing an initial crack. Once the energy release rate reaches the toughness, the crack propagates steadily at the velocity of the imposed field. The test checks crack propagation with a phase-field model against linear elastic fracture mechanics: velocity of the crack and energy balance between the energy release rate and the dissipated energy. The phase-field model (hybrid AT2, see below) and the parameters are specific to this test, not those of the paper: the results are compared with linear elastic fracture mechanics, not with the figures of the paper.

The domain $`\Omega`$ is a rectangle $`[0,30]\times[0,20]`$

```math

\begin{align}
-\nabla\cdot\left(\left((1-d)^2+k\right)\mathbb{C}:\boldsymbol{\varepsilon}\right)&=\mathbf{0} \text{ in }\Omega
\\[6pt]
\mathcal{H}&=\max_{\tau\leq t}\psi^+\left(\boldsymbol{\varepsilon}(\tau)\right) \text{ in }\Omega
\\[6pt]
\frac{\partial f}{\partial d}-\nabla\cdot\frac{\partial f}{\partial\nabla d}&=0 \text{ in }\Omega
\end{align}

```

where $`d`$ is the damage, $`k`$ a residual stiffness, $`\psi^+`$ the tensile part of the elastic energy density (spectral split), $`\mathcal{H}`$ its history and $`f`$ the variational energy density of the AT2 model:

```math

\begin{align}
f(d,\nabla d;\mathcal{H})&=\frac{G_c}{2l_c}\left(d^2+l_c^2|\nabla d|^2\right)+(1-d)^2\mathcal{H}
\\[6pt]
\psi^+(\boldsymbol{\varepsilon})&=\frac{\lambda}{2}\langle\mathrm{tr}\,\boldsymbol{\varepsilon}\rangle_+^2+\mu\sum_i\langle\varepsilon_i\rangle_+^2
\end{align}

```

This is the hybrid model[@ambati2015review], as in the [example 4](../example4/index.md). The model combines four problems, solved in sequence at each time step (staggered scheme, one pass):

1. damage $`d`$, steady Allen-Cahn equation (`AllenCahn` integrator, mobility $`M=1`$) driven by the history of the previous step, with AMR driven by $`d`$;
2. displacement $`(u_x,u_y)`$ (`LinearElasticity`), $`d`$ being an auxiliary variable of the problem;
3. nodal tensile elastic energy $`\psi^+`$ (`ElasticEnergy` integrator with the parameter `elastic_split` set to `spectral`);
4. history $`\mathcal{H}=\max(\mathcal{H},\psi^+)`$ (`ElasticEnergyHistory` property).

!!! tip "Coupling with MFEM-MGIS"
    As in the [example 4](../example4/index.md), the displacement problem (`LinearElasticity`, damage $`d`$ as external state variable) and the tensile elastic energy $`\psi^+`$ (`ElasticEnergy`) will be provided by a mechanical behaviour of MFEM-MGIS. The damage equation and its AMR remain `SLOTH` problems. The stress returned by the behaviour will also give the $`J`$-integral directly, instead of its reconstruction from the displacement in the post-processing script.

### __Initial condition__

The initial crack is the segment $`y=y_0`$, $`0\leq x\leq a_0`$. It is not a geometric slit: it is given by an initial history, following Borden et al.[@borden2012phase] (written here with the regularization length $`l_c`$ of the AT2 energy of this test), $`r`$ being the distance to the segment:

```math

\begin{align}
\mathcal{H}_0&=B\,\frac{G_c}{2l_c}\max\left(0,1-\frac{2r}{l_c}\right)
\\[6pt]
d_0&=\frac{2\mathcal{H}_0}{G_c/l_c+2\mathcal{H}_0}
\end{align}

```

The initial damage $`d_0`$ is the local AT2 solution of the initial history: it is a JSON coefficient depending on the variable $`\mathcal{H}`$ (`set_dependencies`), which drives the pre-refinement of the mesh along the crack. The first damage solve replaces it.

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `E0` | Young's modulus | $`E`$ | $`1`$ |
| `nu` | Poisson's ratio | $`\nu`$ | $`0.2`$ |
| `k` | residual stiffness | $`k`$ | $`10^{-6}`$ |
| `gcl` | fracture toughness over twice the regularization length ($`G_c=1.5`$) | $`G_c/(2l_c)`$ | $`1.5`$ |
| `lc` | regularization length | $`l_c`$ | $`0.5`$ |
| `K` | stress intensity factor of the imposed field | $`K_I`$ | $`1.33`$ |
| `v` | velocity of the imposed field | $`v`$ | $`0.1`$ |
| `a0`, `y0` | initial crack tip | $`(a_0,y_0)`$ | $`(5,10)`$ |
| `B` | amplitude of the initial history | $`B`$ | $`10^{3}`$ |

### __Boundary conditions__

The surfing boundary condition is the mode I displacement field of linear elastic fracture mechanics, centred at the point $`(a_0+vt,\,y_0)`$ which moves at the velocity $`v`$. It is imposed on the whole boundary, in plane strain:

```math

\begin{align}
u_x&=\frac{K_I}{2\mu}\sqrt{\frac{r}{2\pi}}\cos\frac{\theta}{2}\left(\kappa-\cos\theta\right) \text{ on }\partial\Omega
\\[6pt]
u_y&=\frac{K_I}{2\mu}\sqrt{\frac{r}{2\pi}}\sin\frac{\theta}{2}\left(\kappa-\cos\theta\right) \text{ on }\partial\Omega
\end{align}

```

with $`(r,\theta)`$ the polar coordinates centred at $`(a_0+vt,\,y_0)`$ and $`\kappa=3-4\nu`$. These displacements are JSON coefficients depending on the coordinates and on time (`SurfingDisplacementX`, `SurfingDisplacementY`). A Neumann boundary condition is prescribed for the damage:

```math

\begin{align}
{\bf{n}} \cdot{} \nabla d&=0 \text{ on }\partial\Omega
\end{align}

```

### __Numerical scheme__

- Time integration: 200 steps ($`t\in[0,200]`$, $`\delta t=1`$): the imposed field moves by $`v\,\delta t=l_c/5`$ at each step, its centre reaching $`x=25`$ at the end
- Spatial discretization: uniform grid of $`60\times40`$ quadrangles ($`h=l_c`$) refined up to 2 levels by AMR on $`d`$ (Kelly estimator, level difference between neighbouring elements limited to 1): $`h_{min}=l_c/4`$, $`\mathcal{Q}_1`$ elements
- Newton solver: relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-12}`$
- Iterative solver (mechanics): HYPRE_PCG
- Preconditioner (mechanics): HYPRE_BOOMER_AMG for systems

### __Results__ 

In the steady regime, the crack tip follows the centre of the imposed field at the velocity $`v`$, with a constant lag. The tip $`x_{tip}(t)`$ is defined as the furthest point of the line $`y=y_0`$ where $`d\geq0.5`$.

The steady propagation also satisfies Griffith's energy balance: the energy release rate $`J`$ equals the energy dissipated per unit crack length $`\Gamma`$. $`J`$ is computed from the displacement and the damage with the domain form of the $`J`$-integral, on annuli $`r_1<r<r_2`$ around the tip, $`r`$ being the distance to the tip:

```math

\begin{align}
J&=\int_{r_1<r<r_2}\left(\sigma_{ij}\frac{\partial u_i}{\partial x}-W\delta_{1j}\right)\frac{\partial q}{\partial x_j}\,dv,
\qquad
\Gamma=\int\frac{G_c}{2l_c}\left(d^2+l_c^2|\nabla d|^2\right)dy
\end{align}

```

where $`\boldsymbol{\sigma}=\left((1-d)^2+k\right)\mathbb{C}:\boldsymbol{\varepsilon}`$, $`W=\frac{1}{2}\boldsymbol{\sigma}:\boldsymbol{\varepsilon}`$, $`q`$ is equal to 1 inside $`r_1`$, 0 outside $`r_2`$ and linear in between, and $`\Gamma`$ is integrated across the wake of the crack. Without dissipation, $`J`$ does not depend on the annulus: computed on the exact mode I field, it gives $`K_I^2(1-\nu^2)/E`$ within $`0.8\,\%`$ on the annulus $`1<r<2`$ and $`0.1\,\%`$ on the larger ones.

The fields of all the problems are written in a single ParaView file in `Saves/Damage` (time parameter `vtk_unified`). 

The script `plot_results.py` (argument: build directory of the test) plots the position of the tip against the centre of the imposed field, $`J`$ on three annuli against $`\Gamma`$, and the lag of the tip. 

The figure 1 shows that:

- the crack tip propagates at the velocity $`0.099`$ ($`v=0.1`$), with a lag of $`3.15`$ behind the centre of the imposed field, constant from $`t\approx120`$;
- in the steady regime, $`J`$ on the annulus $`1<r<2`$ is equal to $`\Gamma`$ within $`1\,\%`$ ($`J\approx\Gamma\approx2.17`$); the larger annuli include more damaged material behind the tip, where energy is dissipated, and give values $`6`$ to $`9\,\%`$ higher;
- $`\Gamma`$, the toughness of the computation, is about $`1.45\,G_c`$: the hybrid AT2 model damages a band wider than the 1D profile of the [example 5](../example5/index.md), the history being nonzero on both sides of the crack (AT2 has no elastic threshold). As $`\Gamma`$ is above the applied energy release rate $`K_I^2(1-\nu^2)/E=1.70`$, the tip lags behind the centre of the imposed field.

<figure markdown="span">
    ![surfing](img/results.png){  width=1000px}
    <figcaption>Figure 1 : (a) position of the crack tip against the centre of the imposed field, (b) energy release rate $`J`$ on three annuli around the tip against the dissipated energy $`\Gamma`$, (c) lag of the tip
    </figcaption>
</figure>


# **Example 2: stress-assisted diffusion around a pore (Larché-Cahn equilibrium)**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test2/main.cpp)
- JSON file to define the coefficients and the initial conditions: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test2/coefficients.json)
- Python file for verification: [plot_results.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test2/plot_results.py)


### __Statement of the problem__ 

This test corresponds to a 2D simulation of the diffusion of a solute around a pore, in a plate pulled along $`x`$. The solute is attracted by the hydrostatic tension[@larche1973linear]: at equilibrium, its concentration follows the hydrostatic stress $`\sigma_h`$, which is known analytically around a circular hole. The test checks the one-way coupling mechanics $`\rightarrow`$ diffusion through a projected mechanical quantity, as it will be provided by a mechanical behaviour of MFEM-MGIS. The setup (pore described by a phase field, Cahn-Hilliard equation, AMR) is specific to `SLOTH`: the references give the equilibrium relation and the stress field used for the comparison.

Only a quarter of the plate is computed: the domain $`\Omega`$ is a square $`[0,10]\times[0,10]`$, with a pore of radius $`R`$ at the origin.

```math

\begin{align}
\nabla\cdot\left(g(s)\,\mathbb{C}:\boldsymbol{\varepsilon}\right)&=\mathbf{0} \text{ in }\Omega
\\[6pt]
\sigma_h&=\left(\lambda+\frac{2}{3}\mu\right)g(s)\,\mathrm{tr}\,\boldsymbol{\varepsilon} \text{ in }\Omega
\\[6pt]
\frac{\partial c}{\partial t}&=\nabla\cdot\left(M\nabla\mu\right) \text{ in }\Omega
\\[6pt]
\mu&=\frac{\partial f}{\partial c}-\nabla\cdot\frac{\partial f}{\partial\nabla c} \text{ in }\Omega
\end{align}

```

where $`\boldsymbol{\varepsilon}`$ is the strain tensor, $`\mathbb{C}`$ the elasticity tensor of the matrix (Lamé parameters $`\lambda`$, $`\mu`$, plane strain), $`c`$ the solute concentration, $`\mu`$ its chemical potential and $`f`$ the variational energy density:

```math

\begin{align}
f(c,\nabla c;\sigma_h)&=c\ln c+(1-c)\ln(1-c)-\chi\,\sigma_h\,c+\frac{\kappa}{2}|\nabla c|^2
\\[6pt]
g(s)&=k_p+(1-k_p)\,h(s),\qquad h(s)=s^3(6s^2-15s+10)
\end{align}

```

$`s`$ is the solid fraction, phase field describing the pore (1 in the matrix, 0 in the pore), $`g(s)`$ the degraded stiffness of the pore ($`k_p`$: residual stiffness), $`h(s)`$ the interpolation polynomial and $`\chi=\Omega_s/(k_BT)`$ ($`\Omega_s`$: volume of a solute atom).

The model combines four problems, solved in sequence at each time step:

1. solid fraction $`s`$, with AMR driven by $`s`$. The pore does not evolve: $`s`$ is the unknown of a diffusion problem with a zero diffusivity ($`\partial s/\partial t=\nabla\cdot(0\,\nabla s)`$, `Fick` integrator), so that it is transferred to the new mesh by the AMR as the other variables. It is the variable that will carry the porosity in a coupled pore evolution model;
2. displacement $`(u_x,u_y)`$ (`LinearElasticity`);
3. nodal hydrostatic stress $`\sigma_h`$ (`ElasticEnergy` integrator with the parameter `quantity` set to `hydrostatic_stress`);
4. solute concentration $`c`$ and chemical potential $`\mu`$ (`CahnHilliard`, split form), $`\sigma_h`$ being an auxiliary variable of the problem.

The energy density is defined in the JSON file as a variational coefficient:

```json
{
    "expression": "c*log(c) + (1-c)*log(1-c) - chi*sh*c + 0.5*kappa*dot(grad(c),grad(c))",
    "variables": "c",
    "auxiliary_variables": "sh",
    "constants": "(chi:1.0),(kappa:1.0e-3)",
    "variational": true,
    "dimension": 2,
    "class_name": "SoluteEnergy",
    "outputfile": "StressDiffusionCoefficients"
}
```

!!! tip "Coupling with MFEM-MGIS"
    The problems 2 and 3 will be provided by a mechanical behaviour of MFEM-MGIS:

    - the displacement problem (`LinearElasticity`), the stress and the consistent tangent operator being computed by the behaviour;
    - the solid fraction $`s`$ will be an external state variable of the behaviour (degraded stiffness $`g(s)`$);
    - the hydrostatic stress $`\sigma_h`$, projected here by the `ElasticEnergy` integrator, will be computed from the stress returned by the behaviour.

    The phase field $`s`$ and the solute ($`c`$, $`\mu`$) remain `SLOTH` problems.

### __Initial condition__

The initial conditions are JSON coefficients: the pore, a uniform concentration and the consistent chemical potential, defined from the variable $`c`$ (`set_dependencies`):

```math

\begin{align}
s&=\frac{1}{2}\left(1+\tanh\frac{r-R}{w}\right),\qquad
c=c_0,\qquad
\mu=\ln\frac{c}{1-c}
\end{align}

```

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `E0` | Young's modulus of the matrix | $`E`$ | $`100`$ |
| `nu` | Poisson's ratio | $`\nu`$ | $`0.3`$ |
| `kp` | residual stiffness of the pore | $`k_p`$ | $`10^{-4}`$ |
| `sigma` | traction on the right side | $`\sigma`$ | $`1`$ |
| `R` | pore radius | $`R`$ | $`1`$ |
| `w` | interface width of the pore | $`w`$ | $`0.2`$ |
| `chi` | coupling coefficient | $`\chi`$ | $`1`$ |
| `kappa` | gradient coefficient | $`\kappa`$ | $`10^{-3}`$ |
| `c0` | mean concentration | $`c_0`$ | $`0.1`$ |
| - | mobility | $`M`$ | $`1`$ |

### __Boundary conditions__

$`\Gamma_{left}`$ ($`x=0`$) and $`\Gamma_{low}`$ ($`y=0`$) are symmetry lines, the plate is pulled along $`x`$ on $`\Gamma_{right}`$ and $`\Gamma_{up}`$ is free:

```math

\begin{align}
u_x&=0,\quad \sigma_{xy}=0 \text{ on }\Gamma_{left}
\\[6pt]
u_y&=0,\quad \sigma_{xy}=0 \text{ on }\Gamma_{low}
\\[6pt]
\boldsymbol{\sigma}\cdot\mathbf{n}&=(\sigma,0) \text{ on }\Gamma_{right}
\\[6pt]
\boldsymbol{\sigma}\cdot\mathbf{n}&=\mathbf{0} \text{ on }\Gamma_{up}
\end{align}

```

Neumann boundary conditions are prescribed for the solid fraction (formal, its diffusivity being zero) and the solute on the whole boundary (closed system):

```math

\begin{align}
{\bf{n}} \cdot{} \nabla s&=0 \text{ on }\partial\Omega
\\[6pt]
{\bf{n}} \cdot{} \kappa \nabla c&=0 \text{ on }\partial\Omega
\\[6pt]
{\bf{n}} \cdot{} M \nabla \mu&=0 \text{ on }\partial\Omega
\end{align}

```

### __Numerical scheme__

- Time integration: Euler Implicit over the interval $`t\in[0,5]`$ with a time-step $`\delta t=0.01`$. The solute is redistributed around the pore in a time $`R^2/D\approx0.1`$ ($`D=Mf''\approx11`$), then the far field relaxes over the plate.
- Mechanics and projection of $`\sigma_h`$: steady problems solved at each time step
- Spatial discretization: uniform grid of $`50\times50`$ quadrangles ($`h=0.2`$) refined up to 2 levels around the pore by AMR on $`s`$ ($`h=0.05`$), $`\mathcal{Q}_1`$ elements
- Newton solver: relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-12}`$
- Iterative solvers: HYPRE_PCG (mechanics), HYPRE_GMRES (solute)
- Preconditioners: HYPRE_BOOMER_AMG for systems (mechanics), HYPRE_ILU (solute)

### __Results__ 

The hydrostatic stress around a circular hole in plane strain is given by the Kirsch solution, $`\theta`$ being measured from the $`x`$ axis:

```math

\begin{align}
\sigma_h=\frac{1+\nu}{3}\,\sigma\left(1-\frac{2R^2}{r^2}\cos2\theta\right)
\end{align}

```

that is $`1.3\,\sigma`$ at the pole $`(0,R)`$, $`-0.43\,\sigma`$ at $`(R,0)`$ and $`0.43\,\sigma`$ far from the pore. The diffuse interface ($`w/R=0.2`$) smooths these values near the pore: the comparison holds for $`r\geq R+2w`$.

At equilibrium (uniform chemical potential, $`\kappa`$ negligible), the concentration follows the Larché-Cahn, Li-Oriani-Darken relation:

```math

\begin{align}
\ln\left(\frac{c}{1-c}\right)-\chi\,\sigma_h=\text{constant}
\end{align}

```

the constant being set by the conservation of the solute. The solute is enriched where $`\sigma_h>0`$ and depleted where $`\sigma_h<0`$; between two points, the ratio of $`c/(1-c)`$ is exactly $`e^{\chi\,\Delta\sigma_h}`$. The integral of $`c`$, available in the file `time_specialized.csv`, should remain constant over time.

The fields of all the problems are written in a single ParaView file in `Saves/Pore` (time parameter `vtk_unified`). 

The script `plot_results.py` (argument: build directory of the test) plots $`\sigma_h`$ against Kirsch, $`\ln\left(\frac{c}{1-c}\right)-\chi\sigma_h`$, the concentration against the Larché-Cahn equilibrium computed with the Kirsch stress and the approach to equilibrium. 

The figure 1 shows that:

- $`\sigma_h`$ follows the Kirsch solution for $`r\geq R+2w`$;
- $`\ln\left(\frac{c}{1-c}\right)-\chi\sigma_h`$ is uniform and equal to $`\mu`$ in the matrix; the remaining deviations, of order $`5\times10^{-3}`$, lie in the diffuse interface of the pore (gradient term and nodal projection of $`\sigma_h`$);
- the ratio of $`c/(1-c)`$ between $`(0,R+2w)`$ and $`(R+2w,0)`$ is $`2.419`$, equal to $`e^{\chi\Delta\sigma_h}`$ with the stress computed by `SLOTH`, and to $`2.421`$ obtained with the Kirsch stress within $`0.1\,\%`$;
- the spread of $`\mu`$ decreases regularly, down to $`4.5\times10^{-5}`$ at $`t=5`$.

<figure markdown="span">
    ![larche_cahn](img/results.png){  width=1000px}
    <figcaption>Figure 1 : (a) hydrostatic stress along the axes against Kirsch, (b) $`\ln\frac{c}{1-c}-\chi\sigma_h`$ at $`t=5`$, (c) concentration against the Larché-Cahn equilibrium, (d) approach to equilibrium
    </figcaption>
</figure>

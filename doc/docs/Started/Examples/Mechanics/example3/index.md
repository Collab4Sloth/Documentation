
# **Example 3: bi-material bar with a diffuse interface**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test3/main.cpp)
- JSON file to define the coefficients and the initial condition: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test3/coefficients.json)
- Python file for verification: [plot_results.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test3/plot_results.py)


### __Statement of the problem__ 

This test is the diffuse-interface counterpart of the [example 1](../example1/index.md): two materials are separated by an interface described by a phase field $`c`$ (1 in material 1, 0 in material 2), computed by a Cahn-Hilliard equation, and the elastic properties depend on $`c`$. It checks that a field computed by another equation drives the stiffness, as an external state variable of a mechanical behaviour of MFEM-MGIS. A bending problem has no analytical solution with a diffuse interface: the bar is loaded in uniaxial strain instead, for which the displacement is given by an explicit formula for any profile $`c(x)`$.

The domain $`\Omega`$ is a rectangle $`[0,2]\times[0,0.08]`$

```math

\begin{align}
\frac{\partial c}{\partial t}&= \nabla\cdot\left(M\nabla\mu\right) \text{ in }\Omega 
\\[6pt]    
\mu &= \frac{\partial f}{\partial c}-\nabla\cdot\frac{\partial f}{\partial\nabla c} \text{ in }\Omega 
\\[6pt]
\nabla\cdot\left(\lambda(c)\,\mathrm{tr}(\boldsymbol{\varepsilon})\,\mathbf{I}+2\mu(c)\,\boldsymbol{\varepsilon}\right)&=\mathbf{0} \text{ in }\Omega
\end{align}

```

where $`\mu`$ is the chemical potential, $`f`$ the variational energy density, $`\boldsymbol{\varepsilon}`$ the strain tensor and $`\lambda(c)`$, $`\mu(c)`$ the Lamé parameters, interpolated between the two materials:

```math

\begin{align}
f(c,\nabla c)&=A\,c^2(1-c)^2+\frac{\kappa}{2}|\nabla c|^2
\\[6pt]
E(c)&=E_2+(E_1-E_2)\,h(c),\qquad h(c)=c^3(6c^2-15c+10)
\\[6pt]
\lambda(c)&=\frac{E(c)\,\nu}{(1+\nu)(1-2\nu)},\qquad \mu(c)=\frac{E(c)}{2(1+\nu)}
\end{align}

```

$`h(c)`$ being the interpolation polynomial. The model combines two problems, solved in sequence at each time step:

1. phase field $`c`$ and chemical potential $`\mu`$ (`CahnHilliard`, split form);
2. displacement $`(u_x,u_y)`$ (`LinearElasticity`), $`c`$ being an auxiliary variable of the problem.

The Lamé parameters are JSON coefficients depending on the auxiliary variable $`c`$ (`E1` is a SymPy function, hence the names `E_1` and `E_2`):

```json
{
    "expression": "(E_2 + (E_1-E_2)*c**3*(6*c**2-15*c+10))*nu/((1+nu)*(1-2*nu))",
    "variables": "ux,uy",
    "auxiliary_variables": "c",
    "constants": "(E_1:100.0),(E_2:10.0),(nu:0.3)",
    "class_name": "PhaseLambda",
    "outputfile": "DiffuseBarCoefficients"
}
```

!!! tip "Coupling with MFEM-MGIS"
    The displacement problem (`LinearElasticity`) will be solved with a mechanical behaviour of MFEM-MGIS, the phase field $`c`$ being an external state variable of the behaviour (Young's modulus $`E(c)`$). The Cahn-Hilliard problem remains a `SLOTH` problem.

### __Initial condition__

The initial interface is narrower than the equilibrium one:

```math

\begin{align}
c=\frac{1}{2}\left(1+\tanh\frac{x-x_0}{w_0}\right),\qquad \mu=0
\end{align}

```

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `A` | depth of the double-well potential | $`A`$ | $`1`$ |
| `kappa` | energy gradient coefficient | $`\kappa`$ | $`0.02`$ |
| - | mobility | $`M`$ | $`1`$ |
| `x0` | position of the interface | $`x_0`$ | $`1`$ |
| `w0` | width of the initial interface | $`w_0`$ | $`0.05`$ |
| `E_1`, `E_2` | Young's moduli of materials 1 and 2 | $`E_1`$, $`E_2`$ | $`100`$, $`10`$ |
| `nu` | Poisson's ratio | $`\nu`$ | $`0.3`$ |
| `sigma` | traction on the right side | $`\sigma`$ | $`1`$ |

### __Boundary conditions__

The bar is held on $`\Gamma_{left}`$ ($`x=0`$) and pulled along $`x`$ on $`\Gamma_{right}`$ ($`x=2`$); the vertical displacement is blocked on $`\Gamma_{low}`$ and $`\Gamma_{up}`$, without shear traction (uniaxial strain):

```math

\begin{align}
u_x&=0,\quad \sigma_{xy}=0 \text{ on }\Gamma_{left}
\\[6pt]
\boldsymbol{\sigma}\cdot\mathbf{n}&=(\sigma,0) \text{ on }\Gamma_{right}
\\[6pt]
u_y&=0,\quad \sigma_{xy}=0 \text{ on }\Gamma_{low}\cup\Gamma_{up}
\end{align}

```

Neumann boundary conditions are prescribed for the phase field on the whole boundary (closed system):

```math

\begin{align}
{\bf{n}} \cdot{} \kappa \nabla c&=0 \text{ on }\partial\Omega
\\[6pt]
{\bf{n}} \cdot{} M \nabla \mu&=0 \text{ on }\partial\Omega
\end{align}

```

### __Numerical scheme__

- Time integration: Euler Implicit over the interval $`t\in[0,1]`$ with a time-step $`\delta t=0.005`$
- Mechanics: steady problem solved at each time step
- Spatial discretization: uniform grid of $`100\times4`$ quadrangles ($`h=w/10`$), $`\mathcal{Q}_1`$ elements
- Newton solver: relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-12}`$
- Iterative solvers: HYPRE_GMRES (phase field), HYPRE_PCG (mechanics)
- Preconditioners: HYPRE_ILU (phase field), HYPRE_BOOMER_AMG for systems (mechanics)

### __Results__ 

The phase field relaxes to the equilibrium profile of a plane interface:

```math

\begin{align}
c(x)=\frac{1}{2}\left(1+\tanh\frac{x-x_0}{w}\right),\qquad w=\sqrt{\frac{2\kappa}{A}}=0.2
\end{align}

```

The position $`x_0`$ is fixed by the conservation of $`c`$ (symmetric initial profile); the integral of $`c`$, available in the file `time_specialized.csv`, should remain constant over time. The walls are at $`5w`$ from the interface: their effect is of order $`e^{-10}`$.

For the mechanics, the displacement $`\mathbf{u}=(u_x(x),0)`$ satisfies all the boundary conditions: the only strain is $`\varepsilon_{xx}=u_x'`$, hence $`\sigma_{xx}=(\lambda+2\mu)\,u_x'`$, $`\sigma_{yy}=\lambda\,u_x'`$ and $`\sigma_{xy}=0`$ ($`\lambda+2\mu`$ is the oedometric, or constrained, modulus). As $`\sigma_{yy}`$ depends on $`x`$ only, the equilibrium reduces to $`\partial\sigma_{xx}/\partial x=0`$: $`\sigma_{xx}=\sigma`$ is uniform and the bar behaves as springs in series. With $`u_x(0)=0`$, for any profile $`c(x)`$:

```math

\begin{align}
u_x(x)=\sigma\int_0^x\frac{ds}{\lambda(c(s))+2\mu(c(s))}
\end{align}

```

The fields of all the problems are written in a single ParaView file in `Saves/PhaseField` (time parameter `vtk_unified`). 

The script `plot_results.py` (argument: build directory of the test) plots the phase field and the displacement against the analytical solutions and the approach to equilibrium. 

The figure 1 shows that:

- the interface widens;
- the plateaus relax over the bar; 
- the deviation from the equilibrium profile decreases exponentially;
- $`u_x`$ follows the analytical solution.

<figure markdown="span">
    ![diffuse_bar](img/results.png){  width=1000px}
    <figcaption>Figure 1 : (a) phase field at $`t=1`$ against the Cahn-Hilliard equilibrium profile, (b) displacement against the analytical solution, (c) approach to equilibrium
    </figcaption>
</figure>

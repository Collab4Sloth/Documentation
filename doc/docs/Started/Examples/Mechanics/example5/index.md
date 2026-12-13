
# **Example 5: regularized profile of a crack**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test3/main.cpp)
- JSON file to define the crack energy: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test3/coefficients.json)
- Python file for verification: [plot_results.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Fracture/2D/test3/plot_results.py)


### __Statement of the problem__ 

In the phase-field models of brittle fracture, a crack is represented by a damage field $`d`$ equal to 1 on the crack and decaying over the regularization length $`l_c`$. For the AT2 model, the profile that minimizes the crack energy is exponential and its energy per unit crack length is exactly the fracture toughness $`G_c`$[@bourdin2008variational]: this is the basis of the approximation of Griffith's fracture by the phase-field model. The test checks the damage equation and the variational crack energy, without elastic energy.

Half of the crack is computed: the crack is the left side $`x=0`$ of a strip. The domain $`\Omega`$ is a rectangle $`[0,L]\times[0,0.02]`$, $`L=1`$

```math

\begin{align}
\frac{\partial f}{\partial d}-\nabla\cdot\frac{\partial f}{\partial\nabla d}&=0 \text{ in }\Omega
\end{align}

```

where $`f`$ is the variational energy density of the AT2 model without elastic energy:

```math

\begin{align}
f(d,\nabla d)&=\frac{G_c}{2l_c}\left(d^2+l_c^2|\nabla d|^2\right)
\end{align}

```

that is $`-G_c l_c\,\Delta d+\frac{G_c}{l_c}\,d=0`$. The equation is solved as a steady Allen-Cahn equation (`AllenCahn` integrator with the mobility $`M=1`$). The energy density is defined in the JSON file as a variational coefficient:

```json
{
    "expression": "gcl*(d*d + lc**2*dot(grad(d),grad(d)))",
    "variables": "d",
    "constants": "(gcl:5.0),(lc:0.1)",
    "variational": true,
    "dimension": 2,
    "class_name": "CrackEnergyAT2",
    "outputfile": "CrackProfileCoefficients"
}
```

### __Initial condition__

The damage is initialized to zero; the steady problem is linear and solved once.

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `gcl` | fracture toughness over twice the regularization length ($`G_c=1`$) | $`G_c/(2l_c)`$ | $`5`$ |
| `lc` | regularization length | $`l_c`$ | $`0.1`$ |

### __Boundary conditions__

The crack is fully broken on $`\Gamma_{left}`$ ($`x=0`$); Neumann boundary conditions are prescribed elsewhere:

```math

\begin{align}
d&=1 \text{ on }\Gamma_{left}
\\[6pt]
{\bf{n}} \cdot{} \nabla d&=0 \text{ on }\Gamma_{right}\cup\Gamma_{low}\cup\Gamma_{up}
\end{align}

```

### __Numerical scheme__

- Steady problem solved once ($`t\in[0,1]`$, $`\delta t=1`$)
- Spatial discretization: uniform grid of $`100\times2`$ quadrangles ($`h=l_c/10`$), $`\mathcal{Q}_1`$ elements; the solution depends on $`x`$ only
- Newton solver: relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-12}`$ (one iteration: linear problem)

### __Results__ 

The solution and its energy per unit length of the half crack are:

```math

\begin{align}
d(x)&=\frac{\cosh\left((L-x)/l_c\right)}{\cosh(L/l_c)}\simeq e^{-x/l_c}
\\[6pt]
\Gamma&=\int_0^L\frac{G_c}{2l_c}\left(d^2+l_c^2d'^2\right)dx=\frac{G_c}{2}\tanh\frac{L}{l_c}\simeq\frac{G_c}{2}
\end{align}

```

that is half of the toughness, the other half belonging to the other side of the crack ($`L/l_c=10`$: $`\tanh(10)=1-4\times10^{-9}`$). The energy of the finite element solution is slightly above $`\Gamma`$, the minimum being taken over a smaller space; for $`\mathcal{Q}_1`$ elements and an exponential profile, the relative difference is $`(h/l_c)^2/24`$ at leading order. It is obtained by summing the energies of the elements, the nodal values forming a geometric sequence of ratio $`e^{-h/l_c}`$:

```math

\begin{align}
\frac{\Gamma_h}{\Gamma}=\frac{1}{1-e^{-2s}}\left(\frac{s}{3}\left(1+e^{-s}+e^{-2s}\right)+\frac{\left(1-e^{-s}\right)^2}{s}\right)=1+\frac{s^2}{24}+O(s^6),\qquad s=\frac{h}{l_c}
\end{align}

```

The discrete minimizer and the interpolant of the exact profile have the same energy at this order.

The ParaView files are written in `Saves/Damage`. The script `plot_results.py` (argument: build directory of the test) plots the profile against the analytical solution and the pointwise error, and computes the energy of the profile by an exact integration of the piecewise linear solution. The figure 1 shows that:

- the profile follows the analytical solution, with a maximum pointwise error of $`1.5\times10^{-4}`$ near $`x\approx l_c`$; $`d=1`$ is exact on the crack;
- the energy of the profile is $`G_c/2`$ within $`4.17\times10^{-4}`$, that is $`(h/l_c)^2/24`$ with $`h/l_c=0.1`$.

<figure markdown="span">
    ![crack_profile](img/results.png){  width=1000px}
    <figcaption>Figure 1 : (a) damage profile against the analytical solution, (b) pointwise error
    </figcaption>
</figure>

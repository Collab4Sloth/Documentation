
# **Example 7: liquid lens (ternary Cahn-Hilliard model)**

### __Files__ 

- Test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test7/main.cpp)
- Free energy: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test7/coefficients.json)
- Post-processing script: [lens_postprocessing.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/CahnHilliard/2D/test7/lens_postprocessing.py)

### __Statement of the problem__ 

This test is the liquid lens of Boyer and Minjeaud[@boyer2011numerical] (see also [@boyer2010cahn]): a drop of a phase 3 is initially placed at the flat interface between a phase 1 (top) and a phase 2 (bottom). Under the action of the surface tensions, the lens spreads until the dihedral angles at the two triple points satisfy Young's relations.

It validates:

- the [multiphase Cahn-Hilliard equations](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#integrators) with $`n = 3`$ concentrations and a [variational](../../../../Documentation/User/Coefficients/index.md#variational) free energy,
- the [θ-scheme](../../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#theta) on the gradient terms combined with the [average vector field](../../../../Documentation/User/Coefficients/index.md#average) of the bulk free energy,
- the adaptive mesh refinement on several variables.

The three concentrations $`c_1, c_2, c_3`$ and the three chemical potentials $`\mu_1, \mu_2, \mu_3`$ are solved, with the constraint $`c_1 + c_2 + c_3 = 1`$:

```math

\begin{align}
\frac{\partial c_i}{\partial t}&= \nabla\cdot\left(\frac{M_0}{\Sigma_i}\nabla \mu_i\right) \text{ in }\Omega 
\\[6pt]    
\mu_i &= \frac{\partial f}{\partial c_i} - \frac{3}{4}\varepsilon\,\Sigma_i\,\Delta c_i \text{ in }\Omega,
\qquad i = 1, 2, 3
\end{align}

```

with the free energy

```math

\begin{align}
F(c_1, c_2, c_3) = \int_\Omega \left( \frac{3}{8}\varepsilon \sum_{i=1}^{3} \Sigma_i \left|\nabla c_i\right|^2 + f(c_1, c_2, c_3) \right) d\Omega,
\qquad
\Sigma_i = \sigma_{ij} + \sigma_{ik} - \sigma_{jk}
\end{align}

```

where $`\sigma_{ij}`$ is the surface tension between the phases $`i`$ and $`j`$.

#### Bulk free energy

The bulk free energy of Boyer and Minjeaud is

```math

\begin{align}
F_0(c) = \frac{12}{\varepsilon}\left( \sum_{i=1}^{3} \frac{\Sigma_i}{2} c_i^2 (1 - c_i)^2 + 3\Lambda\, c_1^2 c_2^2 c_3^2 \right)
\end{align}

```

and the chemical potentials contain a Lagrange multiplier which enforces the constraint $`c_1 + c_2 + c_3 = 1`$ [@boyer2011numerical]. In `SLOTH`, the bulk free energy $`f`$ is written so that its derivatives $`\partial f/\partial c_i`$ are these chemical potentials, and the constraint is preserved to machine precision with the mobilities $`M_0/\Sigma_i`$. The parameter $`\Lambda`$ (`kappa` in the JSON file) is equal to $`0`$ in this test: the three coefficients $`\Sigma_i`$ are positive (partial spreading).

The bulk energy and the gradient energy are generated from the [JSON file](../../../../Documentation/User/Coefficients/index.md#coef_sympy):

```json
{
    "expression": "3/8*eps*(S1*dot(grad(c1),grad(c1)) + S2*dot(grad(c2),grad(c2)) + S3*dot(grad(c3),grad(c3)))",
    "variables": "c1,c2,c3",
    "constants": "(eps:0.01),(S1:0.4),(S2:1.6),(S3:1.2)",
    "variational": true,
    "dimension": 2,
    "class_name": "TernaryGradientEnergy",
    "outputfile": "TernaryCoefficients"
}
```

#### Parameters

The parameters are those of Table 2 of [@boyer2011numerical]:

| Parameter | Value |
| --- | --- |
| $`\varepsilon`$ | $`0.01`$ |
| $`M_0`$ | $`10^{-4}`$ |
| $`\sigma_{12}`$, $`\sigma_{13}`$, $`\sigma_{23}`$ | $`1`$, $`0.8`$, $`1.4`$ |
| $`\Sigma_1`$, $`\Sigma_2`$, $`\Sigma_3`$ | $`0.4`$, $`1.6`$, $`1.2`$ |
| $`\Lambda`$ | $`0`$ |

: Table 1 - parameters of the liquid lens

The domain is $`\Omega = [0, 0.6]^2`$ with Neumann boundary conditions on all the boundaries.

### __Initial condition__

The lens is a disc of radius $`0.1`$ centred at $`(x_c, y_c) = (0.3, 0.3)`$, on the horizontal interface $`y = y_c`$. With $`r`$ the distance to the centre:

```math

\begin{align}
c_1 &= \frac{1}{2}\left(1 + \tanh\left(\frac{2}{\varepsilon}\min\left(r - 0.1,\, y - y_c\right)\right)\right)
\\[6pt]  
c_2 &= \frac{1}{2}\left(1 - \tanh\left(\frac{2}{\varepsilon}\max\left(0.1 - r,\, y - y_c\right)\right)\right),
\\[6pt]  
c_3 &= 1 - c_1 - c_2
\end{align}

```

and $`\mu_i = 0`$.

### __Numerical scheme__

- Time integration: θ-scheme with $`\theta = 0.6`$ on the gradient terms (scheme SImpl.(0.6) of [@boyer2011numerical]), average vector field of the bulk free energy with a Gauss rule of order 5, $`\delta t = 0.01`$
- Spatial discretization: initial mesh of $`20\times 20`$ $`\mathcal{Q}_1`$ elements, refined around the interfaces
- AMR: `MultiVariableMaxAMR` on $`c_1, c_2, c_3`$ with the Kelly error estimator (maximum error per element $`10^{-5}`$, 3 levels of refinement)
- Newton solver with GMRES and ILU preconditioner

```c++
  TernaryGradientEnergy gradient_energy;
  TernaryBulkEnergy bulk_energy;
  AverageCoefficient bulk_avf(&bulk_energy, QuadRule::gauss(5), Average::Gradient);
  Coefficient free_energy(
      Glossary::FreeEnergy, Scheme::SemiImplicit,
      SumCoefficient({{&gradient_energy, Scheme::Implicit}, {&bulk_avf, Scheme::Implicit}}));
  Coefficient mobility1(Glossary::Mobility, M0 / Sigma1);
  // ...
  TransientOPE oper(spatials, {"CahnHilliard"}, Parameters(Parameter("CahnHilliard.theta", 0.6)),
                    TimeScheme::EulerImplicit, "SplitTimeDerivative");
```

With $`\theta > 1/2`$ and the average vector field, the scheme is first order and unconditionally energy stable; the value $`\theta = 0.6`$ damps the oscillations due to the sharp initial triple points.

!!! note "Non-regression test"
    The non-regression test is limited to 10 time steps ($`t_f = 0.1`$). The results below are obtained with $`t_f = 5`$.

### __Post-processing__

The script `lens_postprocessing.py` reads the VTK outputs and, at each output time:

- extracts the iso-lines $`c_i = c_j`$ of the three interfaces and the two triple points,
- fits a circle on each interface, beyond a distance $`3\varepsilon`$ from the triple points, and computes the dihedral angles $`\theta_1, \theta_2, \theta_3`$ (angle inside each phase),
- computes the length $`L`$ of the lens, the heights $`h_{top}`$ and $`h_{bot}`$ of its upper and lower caps, the volume of each phase and $`\max\left|c_1 + c_2 + c_3 - 1\right|`$,
- compares the angles with Young's relations and the shape with the equilibrium lens (two circular caps with the Young angles and the area of the initial disc).

```bash
python3 lens_postprocessing.py -f Saves/TernaryCahnHilliard --eps 0.01 --sigma 1 0.8 1.4
```

The arguments of `--sigma` are $`\sigma_{12}`$, $`\sigma_{13}`$ and $`\sigma_{23}`$. The script writes `lens_evolution.csv` and the figures below.

### __Results__ 

#### Dihedral angles

At equilibrium, the dihedral angles satisfy Young's relations:

```math

\begin{align}
\frac{\sin\theta_1}{\sigma_{23}} = \frac{\sin\theta_2}{\sigma_{13}} = \frac{\sin\theta_3}{\sigma_{12}},
\qquad \theta_1 + \theta_2 + \theta_3 = 360^\circ
\end{align}

```

| | $`\theta_1`$ | $`\theta_2`$ | $`\theta_3`$ |
| --- | :---: | :---: | :---: |
| Young's relations | $`78.46^\circ`$ | $`145.95^\circ`$ | $`135.58^\circ`$ |
| `SLOTH`, $`t = 5`$ | $`80.85^\circ`$ | $`145.06^\circ`$ | $`134.09^\circ`$ |
| $`\sin\theta_i/\sigma_{jk}`$ (Young: $`0.700`$) | $`0.705`$ | $`0.716`$ | $`0.718`$ |

: Table 2 - dihedral angles at the triple points

The angles reach Young's relations within $`2.5^\circ`$ (Figure 1), with the initial angles $`79^\circ`$, $`101^\circ`$ and $`180^\circ`$. The remaining difference comes from the diffuse triple points (circle fits close to the triple points, interface width $`\varepsilon`$) and from the slow evolution of the shape.

<figure markdown="span">
    ![lens_angles](img/lens_angles.png){  width=900px}
    <figcaption>Figure 1: dihedral angles (left) and ratios of Young's relations (right). Dashed lines: Young's relations
    </figcaption>
</figure>

#### Shape of the lens

The angles are reached quickly, whereas the shape evolves slowly: at $`t = 5`$, the length of the lens ($`L = 0.240`$) and the heights of its caps ($`h_{top} = 0.112`$, $`h_{bot} = 0.055`$) are still far from the equilibrium lens ($`0.226`$, $`0.138`$ and $`0.035`$), see Figure 2. The evolution towards equilibrium is limited by the diffusion of the Cahn-Hilliard equations ($`M_0 = 10^{-4}`$).

<figure markdown="span">
    ![lens_shape](img/lens_shape.png){  width=600px}
    <figcaption>Figure 2: length of the lens and heights of its caps. Dashed lines: equilibrium lens
    </figcaption>
</figure>

<figure markdown="span">
    ![lens_shape](img/initial_shape_amr.png){  width=400px}
    
    ![lens_shape](img/shape_lens_amr.png){  width=400px}
    <figcaption>Figure 3: initial shape (top) and shape at $`5`$ s (bottom) with AMR.
    </figcaption>
</figure>

#### Conservation and energy
The constraint $`c_1 + c_2 + c_3 = 1`$ is satisfied to machine precision (Figure 3). The free energy of the system decreases monotonically (Figure 4), as expected from the energy stability of the scheme, with values close to those of Figure 14 of [@boyer2011numerical].

<figure markdown="span">
    ![lens_volumes](img/lens_volumes.png){  width=450px}
    <figcaption>Figure 4: maximum of |c1 + c2 + c3 - 1| 
    </figcaption>
</figure>

<figure markdown="span">
    ![lens_energy](img/lens_energy.png){  width=900px}
    <figcaption>Figure 5: free energy of the system (left) and twice the energy of the gradient terms (right)
    </figcaption>
</figure>

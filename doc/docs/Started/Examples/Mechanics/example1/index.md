
# **Example 1: bi-material cantilever beam**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test1/main.cpp)
- JSON file to define the Lamé parameters and the traction: [coefficients.json](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test1/coefficients.json)
- Reference results for comparison: [time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Elasticity/2D/test1/ref/time_specialized.csv)


### __Statement of the problem__ 

This test corresponds to the 2D version of [MFEM example 2](https://mfem.org/examples/) (`ex2p`, mesh `beam-quad.mesh`): a cantilever beam made of two materials, clamped on its left side and pulled down on its right side. 

The domain $`\Omega`$ is a rectangle $`[0,8]\times[0,1]`$

```math

\begin{align}
-\nabla\cdot\boldsymbol{\sigma}(\mathbf{u})&=\mathbf{0} \text{ in }\Omega
\\[6pt]
\boldsymbol{\sigma}&=\lambda\,(\nabla\cdot\mathbf{u})\,\mathbf{I}+\mu\left(\nabla\mathbf{u}+\nabla\mathbf{u}^T\right) \text{ in }\Omega
\end{align}

```

where $`\mathbf{u}=(u_x,u_y)`$ is the displacement, $`\boldsymbol{\sigma}`$ the stress tensor and $`\lambda`$, $`\mu`$ the Lamé parameters. The displacement is split into two scalar variables whose blocks are coupled by the Jacobian of the `LinearElasticity` integrator, as for the other equations of `SLOTH`.

The Lamé parameters are piecewise constant, as in MFEM example 2: the material on the clamped side is 50 times stiffer than the other one.

```math

\begin{align}
(\lambda,\mu)&=
\begin{cases}
(\lambda_1,\mu_1), & \text{if } x < x_0
\\
(\lambda_2,\mu_2), & \text{otherwise}
\end{cases}
\end{align}

```

They are defined in the JSON file as functions of the coordinates, the interface $`x=x_0`$ lying on element edges:

```json
{
    "expression": "lambda2 + (lambda1-lambda2)*(1 - sign(x - x0))/2",
    "variables": "ux,uy",
    "coordinates": "x,y",
    "constants": "(lambda1:50.0),(lambda2:1.0),(x0:4.0)",
    "class_name": "TwoMaterialsLambda",
    "outputfile": "BeamCoefficients"
}
```

!!! note "Diffuse interface"
    The [example 3](../example3/index.md) is the diffuse-interface counterpart of this test: the two materials are separated by a Cahn-Hilliard phase field which drives the Lamé parameters.

!!! tip "Coupling with MFEM-MGIS"
    The displacement problem (`LinearElasticity` integrator) will be solved with a mechanical behaviour of MFEM-MGIS: the behaviour integration provides the stress and the consistent tangent operator from the strain, and the piecewise Lamé parameters become material properties of the behaviour.

### __Initial condition__

The problem is linear and steady: the displacement is initialized to zero and computed in one Newton iteration.

### **Parameters used for the test**

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `lambda1`, `mu1` | Lamé parameters of material 1 | $`\lambda_1`$, $`\mu_1`$ | $`50`$ |
| `lambda2`, `mu2` | Lamé parameters of material 2 | $`\lambda_2`$, $`\mu_2`$ | $`1`$ |
| `x0` | position of the interface between the two materials | $`x_0`$ | $`4`$ |
| `g` | vertical traction on the right side | $`g_y`$ | $`-10^{-2}`$ |

### __Boundary conditions__

The beam is clamped on $`\Gamma_{left}`$ ($`x=0`$) and pulled down on $`\Gamma_{right}`$ ($`x=8`$); $`\Gamma_{low}`$ and $`\Gamma_{up}`$ are free:

```math

\begin{align}
\mathbf{u}&=\mathbf{0} \text{ on }\Gamma_{left}
\\[6pt]
\boldsymbol{\sigma}\cdot\mathbf{n}&=(0,g_y) \text{ on }\Gamma_{right}
\\[6pt]
\boldsymbol{\sigma}\cdot\mathbf{n}&=\mathbf{0} \text{ on }\Gamma_{low}\cup\Gamma_{up}
\end{align}

```

The traction is imposed with a Neumann coefficient on $`u_y`$ (`PullDown` in the JSON file).

### __Numerical scheme__

- Steady problem solved once ($`t\in[0,1]`$, $`\delta t=1`$)
- Spatial discretization: uniform grid of $`128\times 16`$ quadrangles (the mesh of `ex2p` after its refinements), $`\mathcal{Q}_1`$ elements
- Newton solver: relative tolerance $`10^{-12}`$, absolute tolerance $`10^{-14}`$ (one iteration: linear problem)
- Iterative solver: HYPRE_PCG, tolerance $`10^{-14}`$
- Preconditioner: HYPRE_BOOMER_AMG for systems (`systems_dimension = 2`)

### __Results__ 

The integrals of $`u_x`$ and $`u_y`$ are available outputs of the simulation (see the file `time_specialized.csv`). The reference values were computed by an independent assembly of the same discrete problem ($`\mathcal{Q}_1`$ elements, exact integration, direct solver).

The problem is symmetric with respect to the mid-plane $`y=1/2`$ up to the sign of the load: by linearity, $`u_x(x,1-y)=-u_x(x,y)`$ and the integral of $`u_x`$ over the beam vanishes. The integral of $`u_x`$ with its negative nodal values set to zero (`integral_to_compute` with the bounds $`[0,10^{30}]`$) is compared instead.

| Quantity | `SLOTH` | Reference |
|----------|---------|-----------|
| $`\int_\Omega u_x\,dv`$, negative nodal values set to zero | $`0.135578`$ | $`0.135578`$ |
| $`\int_\Omega u_y\,dv`$ | $`-1.95708`$ | $`-1.95708`$ |
| $`\min u_y`$ | $`-1.13597`$ | $`-1.13597`$ |

: Table 1 - Comparison with the reference values

The figure 1 shows the deformed beam. The ParaView files are in `Saves/Problem1`: the deformed shape is displayed with the Calculator filter (`ux*iHat+uy*jHat`) followed by Warp By Vector.

<figure markdown="span">
    ![beam](img/beam_deformed.png){  width=1000px}
    <figcaption>Figure 1 : deformed beam (true scale) coloured by the vertical displacement $`u_y`$, with the undeformed mesh
    </figcaption>
</figure>

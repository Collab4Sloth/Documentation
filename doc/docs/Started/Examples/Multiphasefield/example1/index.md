
# **Example 1: sintering of two unequal sized particles**

!!! tip "Step-by-step tutorial"
    The input file of this example is built line by line in the tutorial [Sintering of Two Crystallites, a Coupled Problem](../../../HowTo/Tutorials/Benchmarks/Sintering/index.md) (also available as slides).

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/sintering/test1/main.cpp). The same file is used by the uniform test (`test1`) and by the test with Adaptive Mesh Refinement (`test1_amr`, option `--amr`); the numerical parameters can be changed with command-line options (`./Sintering2Dtest1 --help`).
- Reference results for comparison (regression tests, $`t\in[0,2\cdot 10^{-4}]`$): [test1/ref](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/sintering/test1/ref) and [test1_amr/ref](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/sintering/test1_amr/ref)
- Reference results for comparison (t=2): [time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/sintering/test1/resu/time_specialized.csv)


### __Statement of the problem__ 

This test is a Finite Element version of the sintering test of two unequal sized particles from [@biner2017programming].

Allen-Cahn (AC) and Cahn-Hilliard (CH) equations are solved in a square $`\Omega=[0,50]\times[0,50]`$ using a partitioned algorithm (but the Allen-Cahn equations are tightly coupled).


```math

\begin{align}

(CH)\quad \frac{\partial \rho}{\partial t}
&=
\nabla \cdot
D \nabla
\left(
\frac{\partial f}{\partial \rho}
-
\kappa_{\rho}\nabla^{2}\rho
\right)


\\[5pt]


(AC)\quad \frac{\partial \eta_i}{\partial t}
&=
-L\left(
\frac{\partial f}{\partial \eta_i}
-
\kappa_{\eta}\nabla^{2}\eta_i
\right), \quad i=1,2


\end{align}

```

The mobility coefficient $`D`$ in the Cahn-Hilliard equations is given by:


```math

\begin{align}

D
&=
D_{\mathrm{vol}}p(\rho)
+
D_{\mathrm{vap}}\left[1-p(\rho)\right]
+
D_{\mathrm{surf}}\rho(1-\rho)
+
D_{\mathrm{gb}}
\sum_i \sum_{i\neq m}\eta_i\eta_m

\\[5pt]

p(\rho)&=\rho^3(6\rho^2-15\rho +10)
\end{align}

```

The free energy density is defined by:

```math

\begin{align}

F
&=
\int_V
\left[
f(\rho,\eta_{1\ldots p})
+
\frac{\kappa_{\rho}}{2}(\nabla \rho)^2
+
\sum_i
\frac{\kappa_{\eta}}{2}
(\nabla \eta_i)^2
\right]
\, dv

\end{align}

```

where


```math

\begin{align}

f(\rho,\eta_{i\ldots p})
&=
16\rho^{2}(1-\rho)^{2}
+
\left[
\rho^{2}
+
6(1-\rho)\sum_i \eta_i^{2}
-
4(2-\rho)\sum_i \eta_i^{3}
+
3\left(\sum_i \eta_i^{2}\right)^{2}
\right]

\end{align}

```


### __Initial condition__

The initial condition for the Cahn-Hilliard equation is given by:


```math

\begin{align}

\rho(x,y)=
\begin{cases}
1,
&
(x-25)^2+(y-20)^2 < 100,
\\[4pt]
1,
&
(x-25)^2+(y-35)^2 < 25,
\\[4pt]
0,
&
\text{otherwise}.
\end{cases}
\end{align}

```


The initial conditions for the Allen-Cahn equations are given by:

```math

\begin{align}

\eta_1(x,y)=
\begin{cases}
1,
&
(x-25)^2+(y-20)^2 < 100,
\\[4pt]
0,
&
\text{otherwise}.
\end{cases}

\end{align}

```


```math

\begin{align}

\eta_2(x,y)=
\begin{cases}
1,
&
(x-25)^2+(y-35)^2 < 25,
\\[4pt]
0,
&
\text{otherwise}.
\end{cases}

\end{align}

```


### **Parameters used for the test**

   | Description                          | Symbol                | Value     |
   | ------------------------------------ | --------------------- | --------- |
   | mobility coefficient (AC)            | $`L`$                 | $`10.0`$  |
   | energy gradient coefficient (AC)     | $`\kappa_\eta`$       | $`2`$     |
   | energy gradient coefficient (CH)     | $`\kappa_\rho`$       | $`5`$     |
   | bulk diffusivity in the lattice (CH) | $`D_{\mathrm{vol}}`$  | $`0.04`$  |
   | diffusivity of the vapor phase (CH)  | $`D_{\mathrm{vap}}`$  | $`0.002`$ |
   | surface diffusivity (CH)             | $`D_{\mathrm{surf}}`$ | $`16`$    |
   | grain boundary diffusivity (CH)      | $`D_{\mathrm{gb}}`$   | $`1.6`$   |


### __Boundary conditions__

Neumann boundary conditions are prescribed on boundary of the domain.

### __Numerical scheme__

- Time integration: Euler Implicit over the interval $`t\in[0,2]`$ with a time-step $`\delta t=10^{-4}`$ (20 000 steps, as in Figure 4.12 of [@biner2017programming]).
- Spatial discretization: $`\mathcal{Q}_1`$ finite elements, either a uniform grid with $`N={200}`$ elements in each spatial direction (`test1`), or Adaptive Mesh Refinement (`test1_amr`, option `--amr -n 50 -al 2`): a coarse grid of $`50\times 50`$ elements refined up to two levels with a Kelly error estimator driven by the grain fields $`\eta_1`$ and $`\eta_2`$, so that the finest elements are those of the uniform grid.
- Newton solver: relative tolerance $`10^{-10}`$, absolute tolerance $`10^{-14}`$
- Regression tests (CI) stop after two time-steps ($`t = 2\cdot 10^{-4}`$). The full simulations up to $`t = 2`$, on 4 MPI processes, are registered with the CMake option `SINTERING_LONG_TESTS=ON` and run with `ctest -L LONG` (see [Long simulations](../../../Quality/quality.md#long_tests)).


### __Results__ 

Figure 1 shows the evolution of conserved and non conserved phase-fields at time step $`100`$, $`5000`$, $`12500`$, and $`20000`$ (from top to bottom).
Figure 2 shows the time evolution of two unequal sized particles. 
The results are in good agreement with those presented in [@biner2017programming] (see Figure 4.12 in the reference).

<figure markdown="span">
    ![sintering](img/step100.png){  width=500px}
    ![sintering](img/step5000.png){  width=500px}
    ![sintering](img/step12500.png){  width=500px}
    ![sintering](img/step20000.png){  width=500px}
    <figcaption>Figure 1: evolution of conserved and non conserved phase-fields at time step 100, 5000, 12500, and 20000 (from top to bottom).
    </figcaption>
</figure>

<figure markdown="span">
    ![sintering](img/anim_sintering.gif){ width=500px}
    <figcaption>Figure 2: time evolution of two unequal sized particles.
    </figcaption>
</figure>

### __Uniform mesh versus Adaptive Mesh Refinement__

Figure 3 compares the time evolution of the total free energy and of the number of degrees of freedom computed on the uniform grid and with AMR, both on 4 MPI processes.

<figure markdown="span">
    ![sintering](img/sintering_amr.png){ width=700px}
    <figcaption>Figure 3: total free energy (left) and number of degrees of freedom (right), uniform grid and AMR.
    </figcaption>
</figure>

| | Uniform grid | AMR |
| --- | --- | --- |
| Degrees of freedom (mean) | $`80\,802`$ | $`17\,687`$ |
| Free energy at $`t = 0.01`$ (step 100) | $`267.997`$ | $`268.138`$ |
| Free energy at $`t = 0.5`$ (step 5 000) | $`253.453`$ | $`253.463`$ |
| Free energy at $`t = 1.25`$ (step 12 500) | $`249.993`$ | $`249.999`$ |
| Free energy at $`t = 2`$ (step 20 000) | $`247.745`$ | $`247.751`$ |
| Relative computing time (same machine, 4 MPI processes) | $`1`$ | $`0.22`$ |

Figure 4 compares the density field $`\rho`$ (`c` in the code) at time steps 100, 5 000, 12 500 and 20 000, with the adapted mesh.

<figure markdown="span">
    ![sintering](img/sintering_amr_fields.png){ width=700px}
    <figcaption>Figure 4: density at time steps 100, 5000, 12500 and 20000 (from top to bottom): uniform grid (left), AMR (middle) and adapted mesh (right).
    </figcaption>
</figure>

The two calculations give the same fields and the same evolution of the free energy: the relative difference stays below $`0.05\,\%`$ over the whole simulation. AMR keeps the fine elements in the interfaces only and uses 4.6 times fewer degrees of freedom, which makes the simulation 4.6 times faster.


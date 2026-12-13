
# **Example 4: bubbles in a 2D polycrystal with adaptive mesh refinement**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test2/main.cpp)
- Python file to generate the coefficients: [generate_coefficients.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/generate_coefficients.py)
- Reference results for comparison: [op_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test2/ref/op_time_specialized.csv), [mug_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test2/ref/mug_time_specialized.csv), [mono_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test2/ref/mono_time_specialized.csv), [mono_bdf2_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test2/ref/mono_bdf2_time_specialized.csv)
- Python file to draw the microstructure: [plot_microstructure.py](https://github.com/Collab4Sloth/SLOTH/tree/master/scripts/plot_microstructure.py)


### __Statement of the problem__ 

This test follows the comparison at 1800 K of Kim et al.[@kim2022modeling] (figures 3 and 4 of the paper): gas bubbles on the grain boundaries of a 2D polycrystal of UO$`_2`$ grow by absorbing the vacancies and the gas atoms produced in the grains. Compared with the [example 3](../example3/index.md), the bubbles lie on grain boundaries of all orientations and near triple junctions.

The domain $`\Omega`$ is a square $`[0,20000]\times[0,20000]`$ (lengths in nm), periodic in both directions. The model, its coefficients and the two schemes (staged and monolithic) are those of the [example 3](../example3/index.md), with $`N = 5`$ grains. The coefficients are generated for five grains (`generate_coefficients.py -ng 5 --preset kim`).

The test requires `SLOTH` built with Voro++ (see the [microstructure generator](../../../../Documentation/User/Microstructure/index.md)).

### __Initial condition__

The microstructure is built with the [microstructure generator](../../../../Documentation/User/Microstructure/index.md):

- a periodic Voronoi tessellation of 5 grains, whose seeds are fixed in the test file, or drawn at random with the option `-seed`;
- 14 bubbles of radius $`730`$ nm, placed without overlap on the grain boundaries computed by Voro++ (`face_sites`, seed $`2019`$ of the random numbers);
- diffuse interfaces of width $`480`$ nm, the order parameters forming a partition of unity.

The chemical potentials are initially zero: each phase is at its equilibrium composition.

<figure markdown="span">
    ![test2_micro](img/test2_micro.png){  width=600px}
    <figcaption>Figure 1: initial microstructure, 5 grains and 14 bubbles; the black dots are the seeds of the tessellation
    </figcaption>
</figure>

### **Parameters used for the test**

The parameters are those of the [example 3](../example3/index.md).

### __Boundary conditions__

Periodic boundary conditions are prescribed in both directions.

### __Numerical scheme__

- Time integration over the interval $`t\in[0,1.2\times10^9]`$ (units of $`0.1`$ s), with $`\delta t = \min\left(\max\left(r\,t, \delta t_{min}\right), \delta t_{max}\right)`$, $`r = 10^{-2}`$, $`\delta t_{min} = 1`$, $`\delta t_{max} = 10^5`$
- Free energy of the order parameters: semi-implicit by default (option `-si`), the products of distinct order parameters and the interpolation functions being linearized around the previous time step; fully implicit with the option `-fi` (required by the monolithic scheme)
- Spatial discretization: uniform grid of $`31\times31`$ quadrangles ($`\delta x \simeq 640`$ nm, option `-dx`), with [adaptive mesh refinement](../../../../Documentation/User/AMR/index.md) (option `-amr`, default; `-noamr` for a fixed mesh): Kelly estimator on the order parameters, three passes of pre-refinement of the initial condition, two levels of refinement at most (option `-elm_amr`), threshold $`10^{-4}`$ (option `-erm_amr`). The chemical potentials share the mesh of the order parameters.
- Staged scheme (default): implicit Euler for each problem; Newton solver, HYPRE_GMRES preconditioned by HYPRE_ILU
- Monolithic scheme (options `-mono -fi`): implicit Euler or conservative BDF2 (option `-mbdf2`); Newton solver with the stop at the [round-off floor of the residual](../../../../Documentation/User/Solvers/index.md#nl-solvers), HYPRE_GMRES preconditioned by HYPRE_BOOMER_AMG

!!! note "Non-regression tests"
    The CI runs one time step $`\delta t = 5`$ (two with the conservative BDF2 scheme) on 2 MPI processes, with one level of refinement and the threshold $`10^{-3}`$. With the staged scheme, the integral and the average of the order parameters (relative tolerance $`10^{-4}`$) and the inventory of the gas ($`10^{-2}`$) are compared with the reference results. With the monolithic scheme, the integral of $`\eta_b`$ and the inventories of both species are compared with the reference results (relative tolerance $`10^{-4}`$).

### __Results__ 

With the adaptive mesh refinement, the staged and monolithic schemes give the same results to six significant digits. With the monolithic scheme, the inventories of the vacancies and of the gas are conserved by the time scheme, up to the production, to $`4\times10^{-15}`$ in relative value.

Without adaptive mesh refinement (option `-noamr`), the number of GMRES iterations of the monolithic scheme (20 to 22 per Newton iteration) does not depend on the uniform refinement of the mesh (option `-l`, from 0 to 2), and Newton converges in 3 iterations per time step.

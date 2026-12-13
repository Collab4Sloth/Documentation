
# **Example 5: bubbles on the faces and triple lines of a 3D hexagonal polycrystal**

### __Files__ 

- Full cell: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test3/main.cpp), reference results: [op_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test3/ref/op_time_specialized.csv), [mug_time_specialized.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test3/ref/mug_time_specialized.csv)
- Half cell with a symmetry plane: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test3sym/main.cpp)
- Hexagonal cell (grains, faces and triple lines): [Honeycomb.hpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/common/Honeycomb.hpp)
- Python file to generate the coefficients: [generate_coefficients.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/generate_coefficients.py)
- Python file to draw the microstructure: [plot_microstructure.py](https://github.com/Collab4Sloth/SLOTH/tree/master/scripts/plot_microstructure.py)


### __Statement of the problem__ 

This test follows the figure 3 of Aagesen et al.[@aagesen2019phase]: gas bubbles grow on the grain faces and on the triple lines of a 3D polycrystal of UO$`_2`$. The grains are four hexagonal prisms extruded along $`z`$: the grain faces are vertical, and the triple lines are vertical lines where three grains meet.

The domain $`\Omega`$ is the box $`[0,L_x]\times[0,L_y]\times[0,L_z]`$ with $`L_x = 1039.23`$, $`L_y = 1200`$ and $`L_z = 280`$ (lengths in nm). The model and the two schemes (staged and monolithic) are those of the [example 3](../example3/index.md), with $`N = 4`$ grains and the parameters of Aagesen et al. (`generate_coefficients.py -ng 4 --preset aagesen`). The test is run on two domains:

=== "Full cell"

    The whole box, periodic in the three directions.

=== "Half cell"

    The half box $`[0,L_x/2]\times[0,L_y]\times[0,L_z]`$, cut along the plane $`x = L_x/2`$. The full cell is symmetric with respect to the planes $`x = 0`$ and $`x = L_x/2`$ if the bubbles are: the half cell is computed with zero flux on both faces $`x = 0`$ and $`x = L_x/2`$, and the reflection of its solution gives the solution of the full cell. The four grains are kept.

### __Initial condition__

The grains are the hexagons of the ideal honeycomb (distance between opposite edges: $`600`$ nm), given by hand to the [microstructure generator](../../../../Documentation/User/Microstructure/index.md#topology): Voro++ is not needed. The bubbles of radius $`r = 44`$ nm are placed without overlap, periodic images included, with the densities of Aagesen et al.:

- on the triple lines, $`N_{TJ} = 7.14`$ bubbles per $`\mu\mathrm{m}`$ of line (option `-ntj`): 2 bubbles per line, centered at $`z = 70`$ and $`z = 210`$;
- then on the grain faces, $`N_{GB} = 20`$ bubbles per $`\mu\mathrm{m}^2`$ of face (option `-ngb`): 23 bubbles on the $`1.164\,\mu\mathrm{m}^2`$ of faces of the cell.

In the half cell, the bubbles of the grain faces are placed with the mirror plane $`x = 0`$ (and $`x = L_x/2`$ by periodicity): 11 pairs of bubbles and one bubble centered on the cut. The densities refer to the full cell. The interfaces have a width of $`30`$ nm, and the chemical potentials are initially zero.

<figure markdown="span">
    ![test3_micro](img/test3_micro.png){  width=1000px}
    <figcaption>Figure 1: full cell, slices of the initial microstructure at z = 70, 140 and 210 nm
    </figcaption>
</figure>

<figure markdown="span">
    ![test3_view](img/test3_view.png){  width=600px}
    <figcaption>Figure 2: full cell, 3D view of the initial microstructure with transparent grain boundaries
    </figcaption>
</figure>

<figure markdown="span">
    ![test3sym_micro](img/test3sym_micro.png){  width=1000px}
    <figcaption>Figure 3: bubbles placed with the mirror plane of the half cell, drawn on the full cell (slices at z = 70, 140 and 210 nm)
    </figcaption>
</figure>

### **Parameters used for the test**

Lengths are in nm, times in units of $`0.1`$ s and energy densities in units of $`64\times10^9`$ J.m$`^{-3}`$. The parameters which differ from those of the [example 3](../example3/index.md) are:

| Name              | Description                        | Symbol       | Value                         |
| -----   | ---------------------------------- | ------------ | ----------------------------- |
| `mbar` | height of the multi-well potential | $`m`$ | $`0.0046875`$ |
| `kappa` | gradient energy coefficient | $`\kappa`$ | $`0.52734375`$ |
| `kvb`, `kgb` | curvature of the free energies in the bubbles | $`k^b`$ | $`0.04015625`$ |
| `cvmeq`, `cgmeq` | equilibrium concentrations in the grains | $`c_v^{m,eq}`$, $`c_g^{m,eq}`$ | $`2.507\times10^{-13}`$ |
| `mobility_value` | Allen-Cahn mobility | $`L`$ | $`0.1`$ |
| `diffusivity` | diffusion coefficient of both species | $`D`$ | $`10^{-2}`$ |
| `source_gas` | production rate of the gas atoms | $`s_g`$ | $`2.35\times10^{-10}`$ |
| `source_vac` | production rate of the vacancies | $`s_v`$ | $`10\,s_g`$ |

### __Boundary conditions__

=== "Full cell"

    Periodic boundary conditions are prescribed in the three directions.

=== "Half cell"

    Periodic boundary conditions are prescribed in the $`y`$ and $`z`$ directions. Neumann boundary conditions are prescribed on the faces $`x = 0`$ and $`x = L_x/2`$:

    ```math

    \begin{align} 
    {\bf{n}} \cdot \kappa\nabla \eta_i&=0 \text{ on }x = 0 \text{ and } x = L_x/2
    \\[6pt]
    {\bf{n}} \cdot D\chi\nabla \mu_s&=0 \text{ on }x = 0 \text{ and } x = L_x/2
    \end{align}

    ```

### __Numerical scheme__

- Time integration over the interval $`t\in[0,10^6]`$, with $`\delta t = \min\left(\max\left(r\,t, \delta t_{min}\right), \delta t_{max}\right)`$, $`r = 10^{-2}`$, $`\delta t_{min} = 1`$, $`\delta t_{max} = 4\times10^3`$
- Free energy of the order parameters: semi-implicit by default (option `-si`), fully implicit with the option `-fi` (required by the monolithic scheme)
- Spatial discretization: periodic box of hexahedra of size $`30`$ nm (option `-dx`): $`35\times40\times9`$ hexahedra for the full cell, $`17\times40\times9`$ for the half cell; [adaptive mesh refinement](../../../../Documentation/User/AMR/index.md) by default, as in the [example 4](../example4/index.md) (option `-noamr` for a fixed mesh)
- Staged scheme (default) and monolithic scheme (options `-mono -fi`): as in the [example 4](../example4/index.md)

!!! note "Non-regression tests"
    The 3D tests are registered with the CMake option `FISSIONGAS_3D_TESTS`. On 2 MPI processes and without adaptive mesh refinement, the full cell runs two time steps $`\delta t = 5`$: the integral and the average of the order parameters (relative tolerance $`10^{-4}`$) and the inventory of the gas ($`10^{-2}`$) are compared with the reference results of the staged scheme. The monolithic scheme and the half cell (one time step $`\delta t = 1`$) are run without comparison.

### __Results__ 

The initial fields are analytical and periodic: they do not depend on the partition of the mesh. With the staged scheme, the results on 1 and 12 MPI processes are the same; with the monolithic scheme, they agree to $`10^{-15}`$.

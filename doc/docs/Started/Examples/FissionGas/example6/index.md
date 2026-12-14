
# **Example 6: bubbles in a random 3D polycrystal**

### __Files__ 

- Comprehensive test file: [main.cpp](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test4/main.cpp)
- External CSV file of the seeds of the grains: [seeds_test4.csv](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/test4/seeds_test4.csv)
- Python file to generate the coefficients: [generate_coefficients.py](https://github.com/Collab4Sloth/SLOTH/tree/master/tests/Studies/fissiongas/generate_coefficients.py)
- Python file to draw the microstructure: [plot_microstructure.py](https://github.com/Collab4Sloth/SLOTH/tree/master/scripts/plot_microstructure.py)


### __Statement of the problem__ 

This test extends the [example 5](../example5/index.md) to a random 3D polycrystal: the grains are general polyhedra, with grain faces of all orientations, a connected network of triple lines, and corners (quadruple points) where four grains meet. It is the starting point for the study of the bubbles at the corners, of the interconnection of the bubbles along the triple lines, and of a coupling with fracture mechanics.

The domain $`\Omega`$ is a cube of side $`L = 1200`$ nm (option `-L`), periodic in the three directions. The model, its parameters and the two schemes are those of the [example 5](../example5/index.md), with $`N = 8`$ grains (`generate_coefficients.py -ng 8 --preset aagesen`).

The test requires `SLOTH` built with Voro++ (see the [microstructure generator](../../../../Documentation/User/Microstructure/index.md)).

### __Initial condition__

The microstructure is built with the [microstructure generator](../../../../Documentation/User/Microstructure/index.md):

- a periodic Voronoi tessellation of 8 grains, whose seeds are drawn at random (seed $`2026`$ of the random numbers, option `-seed`) at least $`300`$ nm apart (option `-dmin`); with the default seeds, the cube holds 63 grain faces, 110 triple lines ($`27.6\,\mu\mathrm{m}`$) and 55 corners;
- bubbles of radius $`r = 44`$ nm (option `-r`; lognormal radii of standard deviation `-rsd` if positive), placed without overlap, periodic images included: first 4 bubbles on the corners (option `-nc`), then $`N_{TJ} = 4`$ bubbles per $`\mu\mathrm{m}`$ of triple line (option `-ntj`), then $`N_{GB} = 20`$ bubbles per $`\mu\mathrm{m}^2`$ of grain face (option `-ngb`), i.e. 4, 111 and 166 bubbles, about $`5.8\,\%`$ of the volume;
- diffuse interfaces of width $`30`$ nm, the order parameters forming a partition of unity.

The chemical potentials are initially zero.

<figure markdown="span">
    ![test4_micro](img/test4_micro.png){  width=1000px}
    <figcaption>Figure 1: slices of the initial microstructure at z = 300, 600 and 900 nm
    </figcaption>
</figure>

<figure markdown="span">
    ![test4_view](img/test4_view.png){  width=600px}
    <figcaption>Figure 2: 3D view of the initial microstructure with transparent grain boundaries
    </figcaption>
</figure>

!!! warning "Density of bubbles on the triple lines"
    The density of the [example 5](../example5/index.md), $`N_{TJ} = 7.14`$ bubbles per $`\mu\mathrm{m}`$, cannot be placed here: the triple lines of a random 3D polycrystal are short (about $`250`$ nm on average), and the random placement without overlap gets stuck near $`5`$ bubbles per $`\mu\mathrm{m}`$ with a radius of $`44`$ nm. The default value $`N_{TJ} = 4`$ gives about one bubble per triple line.

The seeds can also be read from an external CSV file (option `-csv`, see the [microstructure generator](../../../../Documentation/User/Microstructure/index.md#tessellation)): the box lengths on the first line, equal to `-L`, then one sphere per line, `x , y , z , r , phase`. The file must give 8 grains. The file `seeds_test4.csv`, copied in the build directory, holds the default random seeds: the option `-csv seeds_test4.csv` gives the same seeds and bubbles as the default run.

### **Parameters used for the test**

The parameters are those of the [example 5](../example5/index.md).

### __Boundary conditions__

Periodic boundary conditions are prescribed in the three directions.

### __Numerical scheme__

- Time integration over the interval $`t\in[0,10^6]`$, with $`\delta t = \min\left(\max\left(r\,t, \delta t_{min}\right), \delta t_{max}\right)`$, $`r = 10^{-2}`$, $`\delta t_{min} = 1`$, $`\delta t_{max} = 4\times10^3`$
- Spatial discretization: periodic box of $`40^3`$ hexahedra of size $`30`$ nm (option `-dx`); [adaptive mesh refinement](../../../../Documentation/User/AMR/index.md) by default, as in the [example 4](../example4/index.md)
- Staged scheme (default) and monolithic scheme (options `-mono -fi`): as in the [example 4](../example4/index.md)

!!! note "Non-regression tests"
    The test is registered with the CMake option `FISSIONGAS_3D_TESTS`: one time step $`\delta t = 5`$ on 2 MPI processes, on a coarse mesh (option `-dx 80`) and without adaptive mesh refinement, with the staged and monolithic schemes. There is no comparison with reference results: the coarse mesh does not resolve the interfaces, and the test only checks that the case runs.
